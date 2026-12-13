# Run from this directory with Rscript --vanilla run_analysis.R.
# --saved reuses the saved model fits after input hash checks.
args<-commandArgs(trailingOnly=TRUE)
stopifnot(file.exists("code/data.R"))
stages<-c("analysis",if(!"--saved"%in%args)"models","topics","validation","figures")
for(stage in stages){
  message("Running ",stage)
  status<-system2(file.path(R.home("bin"),"Rscript"),c("--vanilla",paste0("code/",stage,".R")))
  if(status!=0L)stop("Stage failed: ",stage)
}
message("R tables and figures complete. To rebuild both PDF books for this release, run python3 code/report.py.")
