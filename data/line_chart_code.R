rm(list=ls())
library(ggplot2)

# Load data from file
Climate_scenarios <- read.csv('line_chart_data_1.csv')
gresults <- read.csv('line_chart_data_2.csv')

# Specify color scheme
map=c("1.5 C"="red","1.7 C"="#007dc3","2 C"="orange","Business-as-Usual"="#003e7e","Increased Ambition"="#7EC143","All-Out"="#9e005d")

# Fig dimensions mm
Width1x1=16
Height1x1=10
Width1x2=21
Height1x2=10

Width2x2=21
Height2x2=15.5
Width2x3=22
Height2x3=14

# Plot figure
fig=ggplot(Climate_scenarios %>% subset(Year<2061),aes(x=Year,y=Value))+
  geom_line(aes(col=Target),linewidth=0.7,linetype="dashed")+theme_classic()+
  scale_y_continuous(expand=c(0,0),breaks=seq(0,15,3),limits=c(0,15))+
  scale_x_continuous(expand=c(0,0),breaks=seq(2010,2100,10),limits=c(2010,2061))+
  labs(y=expression("Well-to-Wheel CO"[2]*" emissions (gigatonnes)"),x=NULL)+
  theme(legend.position="top",legend.title=element_blank(),
        text = element_text(family = "Noto Sans"), 
        panel.grid.major.y=element_line(color="#6e7584", size = 0.05),
        axis.text=element_text(size=7, color="#424d5c"), 
        axis.title=element_text(size=7, color="#424d5c",face="bold"),
        legend.text=element_text(size=7, color="#424d5c"),
        panel.background = element_rect(fill = "#f5f7fa"))+
  geom_line(data=gresults ,aes(x=Year,y=(WTW/10^15),col=Scenario),linewidth=1)+
  scale_color_manual(values=map)+
  guides(colour = guide_legend(nrow = 1))

plot(fig)

# Save figure
ggsave(paste0("line_chart.svg"), plot = fig,dpi=300,
       scale = 1, width = Width1x1, height = Height2x2, units = c("cm"))