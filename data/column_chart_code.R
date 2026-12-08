rm(list=ls())
library(ggplot2)

# Load data from file
gdf <- read.csv('column_chart_data.csv')

# Specify colors
ITFcolours_vehicle=c("Other"="#939598","Passenger Cars"="#7EC143","Aircraft"="#003e7e")

# Fig dimensions mm
Width1x1=16
Height1x1=10
Width1x2=21
Height1x2=10

Width2x2=21
Height2x2=15.5
Width2x3=22
Height2x3=14

# Generate some additional statistics for callouts on the figure
labely=gdf %>% group_by(Data,IncomeLabel) %>% summarise(Valuepercap=sum(Valuepercap),Value=sum(Value,na.rm=T))
labely=labely %>% group_by(Data) %>% mutate(Share=round((Value/sum(Value))*100))
labely$Share=paste0(labely$Share,"%")
labely$Valuepercap[grepl("PKM",labely$Data)]=labely$Valuepercap[grepl("PKM",labely$Data)]+2.5#change vertical offset of label
labely$Valuepercap[grepl("TTW",labely$Data)]=labely$Valuepercap[grepl("TTW",labely$Data)]+0.25#change vertical offset of label
dummy=data.frame("IncomeLabel"=rep("Highest 5%",2),"Data"=unique(gdf$Data),"Valuepercap"=c(47,5))

TTWcally=4.5
PKMcally=43
callout=data.frame(x=c(3.3,3.1),y=c(PKMcally,TTWcally),Data=c("PKM (1000s) per capita","TTW (Tonnes CO2e) per capita"),label=c("Share of total PKM","Share of total emissions"))

arrow_data <- data.frame(
  x_start = c(4.2,4.2),   # Start position of the arrow (numeric for flexibility)
  y_start = c(PKMcally,TTWcally),   # Start vertical position (where the callout text is)
  x_end = c(4.7,4.7),       # End position of the arrow (numeric index of "B")
  y_end = c(PKMcally,TTWcally),       # End vertical position
  Data = c("PKM (1000s) per capita","TTW (Tonnes CO2e) per capita")    # Facet to target
)

# Plot the figure
Fig=ggplot(gdf,aes(x=IncomeLabel,y=Valuepercap))+geom_col(aes(fill=Vehicle_type))+facet_wrap(~Data,scales="free")+
  geom_blank(data=dummy,aes(x=IncomeLabel,y=Valuepercap))+#for y axis limits
  scale_y_continuous(expand=c(0,0),limits=c(0,NA))+theme_classic()+scale_fill_manual(values=ITFcolours_vehicle)+
  labs(y=NULL,x="Income group")+
  theme(legend.position = "bottom",legend.title = element_blank(),
        panel.background = element_rect(fill = "#f5f7fa"),
        text = element_text(family = "Noto Sans"), 
        panel.grid.major.y=element_line(color="#6e7584", size = 0.05),
        plot.margin=unit(c(0.3,0.8,0.1,0.1), 'cm'),panel.spacing = unit(1.5, "lines"),
        #strip.background = element_rect(colour = "black", fill=NA, linewidth=0.5),
        strip.text = element_text(hjust = 0, color="#003e7e"), strip.background = element_rect(color = "#f5f7fa", fill = "#f5f7fa"),
        #panel.border = element_rect(colour = "black", fill=NA, linewidth=0.5)
  )+geom_text(data=labely,aes(x=IncomeLabel,y=Valuepercap,label=Share))+
  geom_text(data=callout,aes(x=x,y=y,label=label),size=3.5,inherit.aes = FALSE)+
  geom_curve(data = arrow_data,aes(x = x_start, y = y_start, xend = x_end, yend = y_end),
             inherit.aes = FALSE,arrow = arrow(length = unit(0.2, "cm")), # Arrow specifications
             curvature = -0.2,  # Adds a slight curve to the arrow
             color = "black",
             linewidth = 0.7
  )

plot(Fig)

# Save as SVG
ggsave(paste0("column_chart.svg"), plot = Fig,dpi=300,
       scale = 1, width = Width1x2, height = Height1x2, units = c("cm"))
