###############################################################################
## Soil erosion - exercise helper (not a finished submission!)
## Markus Möller, Julius Kühn Institute (JKI)
## -------------------------------------------------------------------------
## Potential soil loss by water after the ABAG (DIN 19708):  A = R * K * LS  [t/(ha*a)]
## Exercise question: how strongly does the result depend on the INPUT DATA?
##   K from two soil sources (VBK vs. soil taxation)
##   LS in two variants      (free slope length vs. field-block limitation)
##
## This script demonstrates the two technically demanding building blocks:
##   BLOCK A: coupling of R and SAGA-GIS (package Rsagacmd) -> LS factor
##   BLOCK B: machine learning (random forest) -> "variable importance"
##
## Area: Könnern.  DEM: 90 m only
###############################################################################


## ===========================================================================
## 0) SETTINGS  --  only THIS block needs to be adapted
## ===========================================================================
## Tip: open the project folder as an RStudio project -> relative paths, no
## machine-specific absolute path needed (reproducibility!).
PROJ.DIR <- getwd()

DATA.DIR <- file.path(PROJ.DIR, "INPUT")
OUT.DIR  <- file.path(PROJ.DIR, "OUTPUT")
dir.create(OUT.DIR, showWarnings = FALSE)

## Path to the SAGA program file "saga_cmd"  ->  ADAPT:
##   Windows : "C:/Program Files/SAGA/saga_cmd.exe"
##   macOS   : "/Applications/SAGA.app/Contents/MacOS/saga_cmd"
##   Linux   : "/usr/bin/saga_cmd"
SAGA.BIN <- "/Applications/SAGA.app/Contents/MacOS/saga_cmd"   # <- ADAPT

EPSG       <- 31468   # Gauss-Krueger zone 4 (study area Könnern)
RESOLUTION <- 90      # we restrict ourselves to the 90 m DEM

## Input files in the folder INPUT/ (names as in the reference dataset)
DEM.FILE     <- "DGM90_EPSG31468.asc"               # digital elevation model
FIELDBLOCKS  <- "Koennern_Feldblock_EPSG31468.shp"  # field blocks / parcel boundaries
SOIL.VBK     <- "Koennern_VBK_EPSG31468.shp"        # K value in column "K_Faktor"
SOIL.BS      <- "Koennern_BS_EPSG31468.shp"         # K value in column "KBxKH_BSGB"
RFACTOR.FILE <- "R-Faktor_EPSG31468.tif"            # R after Auerswald et al. 2019


## ===========================================================================
## 1) PACKAGES
## ===========================================================================
need <- c("terra", "sf", "Rsagacmd", "caret", "ranger", "corrplot")
new  <- need[!need %in% installed.packages()[, "Package"]]
if (length(new)) install.packages(new)
invisible(lapply(need, library, character.only = TRUE))

set.seed(123)  # determinism: same random numbers -> reproducible result

target_crs <- paste0("EPSG:", EPSG)


## ===========================================================================
## BLOCK A  --  LS factor with SAGA-GIS (R  <->  SAGA coupling)
## ---------------------------------------------------------------------------
## Both variants use the SAME algorithm (LS Factor, Field Based).
## Only the slope-length limitation varies:
##   LS_free : slope length runs freely across the whole slope
##   LS_fb   : field-block boundaries act as a BARRIER (limit the slope length)
## ===========================================================================

## Start the SAGA session (rasters are exchanged as terra objects)
saga <- saga_gis(saga_bin = SAGA.BIN, raster_backend = "terra")

## Read the DEM and set the CRS (the .asc file carries no CRS itself)
dem <- terra::rast(file.path(DATA.DIR, DEM.FILE))
dem
terra::crs(dem) <- target_crs

## Fill sinks (prerequisite for a stable flow calculation)
dem_fill <- saga$ta_preprocessor$fill_sinks_planchon_darboux_2001(dem = dem)

## Variant 1 -- LS WITHOUT limitation
ls_free <- saga$ta_hydrology$ls_factor_field_based(dem = dem_fill, method = 0)

## Variant 2 -- LS WITH field-block limitation (parcel boundaries as a barrier)
fields  <- sf::read_sf(file.path(DATA.DIR, FIELDBLOCKS))
ls_fb   <- saga$ta_hydrology$ls_factor_field_based(dem = dem_fill,
                                                   fields = fields, method = 0)

## IMPORTANT: here SAGA returns a LIST of output rasters (not a single
## raster). Check with names(ls_free) -- usually includes "ls_factor".
## Pick the LS raster robustly (also if there are several outputs/names):
get_ls <- function(x) {
  if (inherits(x, "SpatRaster")) return(x)                 # already a raster
  stopifnot(is.list(x))
  rs  <- x[vapply(x, inherits, logical(1), "SpatRaster")]  # keep rasters only
  hit <- grep("ls", names(rs), ignore.case = TRUE)         # element with "ls" in its name
  if (length(hit)) rs[[hit[1]]] else rs[[1]]
}
ls_free <- get_ls(ls_free)
ls_fb   <- get_ls(ls_fb)

## Ensure the CRS (SAGA grids occasionally lose it)
terra::crs(ls_free) <- target_crs
terra::crs(ls_fb)   <- target_crs


## ===========================================================================
## 2) K factor  --  bring two soil sources onto the DEM raster
## ---------------------------------------------------------------------------
## The difference between the K variants comes SOLELY from the data source.
## The K values already exist as an attribute in the shapefiles (do not derive
## them from a texture-class table first).
## ===========================================================================

template <- dem * 0  # empty target raster with the geometry of the 90 m DEM

vbk <- terra::vect(file.path(DATA.DIR, SOIL.VBK))
bs  <- terra::vect(file.path(DATA.DIR, SOIL.BS))

## Safety net: enforce the same CRS
if (!terra::same.crs(vbk, template)) vbk <- terra::project(vbk, template)
if (!terra::same.crs(bs,  template)) bs  <- terra::project(bs,  template)

k_vbk <- terra::rasterize(vbk, template, field = "K_Faktor")
k_bs  <- terra::rasterize(bs,  template, field = "KBxKH_BSGB")


## ===========================================================================
## 3) R factor  --  resample the existing raster onto the DEM raster
## ===========================================================================
r_raw <- terra::rast(file.path(DATA.DIR, RFACTOR.FILE))
if (!terra::same.crs(r_raw, template)) r_raw <- terra::project(r_raw, template)
r_fac <- terra::resample(r_raw, template, method = "bilinear")

## Alternative in the spirit of the sensitivity question: set R CONSTANT. R then
## scales only the level, not the spatial pattern. For example:
##   r_fac <- template * 0 + <R value>


## ===========================================================================
## 4) All factors onto ONE common raster -> then multipliable
## ===========================================================================
ls_free <- terra::resample(ls_free, template)
ls_fb   <- terra::resample(ls_fb,   template)
## Now R, K, LS share identical CRS, extent and resolution.


## ===========================================================================
## 5) Four A maps (2x2 design):  A = R * K * LS  [t/(ha*a)]
## ---------------------------------------------------------------------------
## NoData propagation happens automatically: A is NA wherever a factor is NA.
## ===========================================================================
A_KVBK_LSfree <- r_fac * k_vbk * ls_free
A_KVBK_LSfb   <- r_fac * k_vbk * ls_fb
A_KBS_LSfree  <- r_fac * k_bs  * ls_free
A_KBS_LSfb    <- r_fac * k_bs  * ls_fb

A <- c(A_KVBK_LSfree, A_KVBK_LSfb, A_KBS_LSfree, A_KBS_LSfb)
names(A) <- c("A_KVBK_LSfree", "A_KVBK_LSfb", "A_KBS_LSfree", "A_KBS_LSfb")

terra::writeRaster(A, file.path(OUT.DIR, paste0(names(A), ".tif")),
                   overwrite = TRUE)

## Summary statistics per variant (for the relative comparison)
stats <- data.frame(
  Variant  = names(A),
  Mean     = as.numeric(terra::global(A, "mean", na.rm = TRUE)[, 1]),
  SD       = as.numeric(terra::global(A, "sd",   na.rm = TRUE)[, 1])
)
print(stats)
write.csv(stats, file.path(OUT.DIR, "summary_stats.csv"), row.names = FALSE)

## Example difference maps (isolate the effect):
dK_LSfb <- A_KBS_LSfb - A_KVBK_LSfb    # effect of the soil source (LS fixed)
dLS_BS  <- A_KBS_LSfb - A_KBS_LSfree   # effect of the LS limitation (soil source fixed)


## ===========================================================================
## BLOCK B  --  importance of the factors
## ---------------------------------------------------------------------------
## Which factor drives the spatial variation of A most strongly?
##   6a) correlation matrix of the factors
##   6b) random forest -> variable importance
## (Example for the variant K_BS x LS_fb; transferable to the others.)
## ===========================================================================

## Factors + target variable A into a table (complete cells only)
stk <- c(r_fac, k_bs, ls_fb, A_KBS_LSfb)
names(stk) <- c("R", "K", "LS", "A")
df <- terra::as.data.frame(stk, na.rm = TRUE)
df <- df[df$A > 0, ]

## 6a) correlation matrix
corrplot::corrplot(cor(df), method = "number", type = "upper")
## Note: if R is set constant it has no variance -> cor(R, .) = NA.
## This is NOT an error but the key message: a constant factor cannot
## explain the spatial pattern.

## 6b) random forest: A ~ R + K + LS, then variable importance
idx   <- caret::createDataPartition(df$A, p = 0.75, list = FALSE)
train <- df[idx, ]
test  <- df[-idx, ]

ctrl <- caret::trainControl(method = "cv", number = 5)
grid <- expand.grid(mtry = 2, splitrule = "variance", min.node.size = 5)

rf <- caret::train(A ~ R + K + LS, data = train,
                   method = "ranger", trControl = ctrl,
                   tuneGrid = grid, importance = "impurity")

print(rf)
print(caret::varImp(rf))    # which factor explains the variation of A the most?
plot(caret::varImp(rf))


## ===========================================================================
## NEXT STEPS
## ---------------------------------------------------------------------------
## - compare all four A maps and difference maps (relative comparison)
## - interpret the importance of the factors
## - document code + results on Codeberg, create a Zenodo deposit
##   (template: 10.5281/zenodo.18743008; JKI guide to code publication)
## ===========================================================================
