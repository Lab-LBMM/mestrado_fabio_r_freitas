
#Import packages
suppressPackageStartupMessages({
  library(tidyverse)
  library(argparse)
  library(scales)
})

#create parser object
parser <- ArgumentParser()

#Argument for input
parser$add_argument(
  "-v","--version",
  action="version",
  version="%(prog)s 1.0.0"
)

parser$add_argument(
  "-i",
  "--input",
  type = "character",
  default = "./",
  help = "Path to the output folder from metaQUAST"
)

parser$add_argument(
  "-o",
  "--output",
  type = "character",
  default = "./",
  help = "Path to output."
)

args <- parser$parse_args()

#Input path
path <- args$input
#Output path
output <- args$output
dir.create(output)

#Files list
metaquast_reports_path <- list.files(path, pattern = "transposed_report.tsv", full.names = TRUE, recursive = TRUE )
metaquast_reports_list <- list.dirs(path, full.names = FALSE, recursive = FALSE)

#Import files
metaQUAST_reports <- metaquast_reports_path %>% map(~read_tsv(., col_names = TRUE))

#Merge files and 
metaQUAST_all <- metaQUAST_reports %>% bind_rows() %>% filter(!str_detect(Assembly, "ASBM4")) %>%
  separate(col = Assembly,
           into = c("Sample", "Assembly"),
           sep = "_",
           extra = "merge")

#selecting the metrics
cumulative <- c("Total length", "# contigs")
proportional <- c("# misassemblies", "Largest contig", "N50", "# mismatches per 100 kbp")
all_metrics <- c(cumulative, proportional)

metaQUAST_resume <- metaQUAST_all %>% mutate(across(.cols = all_of(all_metrics), .fns = ~as.numeric(.))) %>% 
  group_by(Assembly) %>% summarise(across(.cols = all_of(all_metrics), .fns = ~mean(.,na.rm = TRUE))) %>%
  mutate(across(.cols = all_of(cumulative), .fns = function(x) {if_else(str_detect(Assembly, regex("co", ignore_case = TRUE)), x/3, x)}))

metaQUAST_long <- metaQUAST_resume %>%
  pivot_longer(cols = all_of(all_metrics), names_to = "Metrics", values_to = "Values")

metaQUAST_plot <- metaQUAST_long %>% ggplot(aes(x = Assembly, y= Values, fill = Assembly))+
  geom_col()+ scale_fill_brewer(type= "div", palette = "Paired")+
  facet_wrap(~ Metrics, scales = "free_y", ncol = 2)+
  scale_y_continuous(labels = label_number(big.mark = ".", decimal.mark = ","))+
  labs(title = "MetaQUAST metrics by Assembly",
       x = "Assembly",
       y = NULL)+
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    strip.text = element_text(face = "bold")
  )

ggsave(paste0(args$output, "/metaQUAST_plot.png"), plot = metaQUAST_plot, width = 10, height = 8)

