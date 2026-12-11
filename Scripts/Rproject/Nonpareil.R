
#Import packages
suppressPackageStartupMessages({
library(argparse)
library(Nonpareil)
library(dplyr)
library(ggplot2)})

#Argparse options
parser <- ArgumentParser(prog = "Nonpareil plot", description = "Creates a plot for nonpareil results")

parser$add_argument(
  "-v","--version",
  action="version",
  version="%(prog)s 1.0.0"
)

parser$add_argument(
  "-s", "--set",
  default = "./",
  help = "Input a set of .npo nonpareil file - path to the folder"
)

parser$add_argument(
  "-r", "--remove",
  default = "",
  help = "Remove a pattern from files name"
)

args <- parser$parse_args()

#Path of the set of files
path <- args$set

#List of files and path added to files
list_npo_path <- list.files(path, pattern ="\\.npo$" , full.names = TRUE)
list_npo_label <- basename(list_npo_path)

#Remove a pattern of the file names
list_npo_label <- gsub(args$remove, "", list_npo_label) %>% gsub("\\.npo","",.)

#Open a png
png(
  filename = file.path(args$set, "nonpareil.png"),
  width = 10,
  height = 7,
  units = "in",
  res = 300
)

#Nonpareil curves
nps <- Nonpareil.set(
  files = list_npo_path,
  labels = list_npo_label,
  plot.opts = list(plot.observed = FALSE, model.lwd = 2, xaxt = "n",xlab = "Sequencing Effort")
)
#Change axis to show more informative labels
axis(
  side = 1L,
  at = 10L^seq(3L, 12L, by = 3L),
  labels = paste(1L, c("Kbp", "Mbp", "Gbp", "Tbp"))
)

# Show the estimated values
print(nps)

# Show current coverage (as %)
summary(nps)[, "C"] * 100

# Extract Nd diversity index
summary(nps)[, "diversity"]

# Extract sequencing effort for nearly complete coverage (in Gbp)
summary(nps)[, "LRstar"] / 1e9

# Predict coverage for a sequencing effort of 10Gbp
sapply(nps$np.curves, predict, 10e9)

#Save the png
dev.off()
