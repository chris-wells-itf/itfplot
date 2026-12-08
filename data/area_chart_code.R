rm(list=ls())
library(ggplot2)

# Load data from file
gresults <- read.csv('area_chart_data.csv')

# Fig dimensions mm
Width1x1=16
Height1x1=10
Width1x2=21
Height1x2=10

Width2x2=21
Height2x2=15.5
Width2x3=22
Height2x3=14

# Calculate some statistics for the callouts
gresults2 <- gresults %>% filter(SectorReduced=="Freight Emissions (TTW)") %>% group_by(Year) %>%
  summarise(Total = sum(Value), n = n())
gresults3 <- gresults %>% filter(SectorReduced=="Passenger Emissions (TTW)") %>% group_by(Year) %>%
  summarise(Total = sum(Value), n = n())
#2030
gresults_f<- gresults2 %>% filter(Year == 2030)
val_2030_f <-gresults_f$Total
gresults_p<- gresults3 %>% filter(Year == 2030)
val_2030_p <-gresults_p$Total
#2040
gresults_f<- gresults2 %>% filter(Year == 2040)
val_2040_f <-gresults_f$Total
gresults_p<- gresults3 %>% filter(Year == 2040)
val_2040_p <-gresults_p$Total
#2050
gresults_f<- gresults2 %>% filter(Year == 2050)
val_2050_f <-gresults_f$Total
gresults_p<- gresults3 %>% filter(Year == 2050)
val_2050_p <-gresults_p$Total
#2060
gresults_f<- gresults2 %>% filter(Year == 2060)
val_2060_f <-gresults_f$Total
gresults_p<- gresults3 %>% filter(Year == 2060)
val_2060_p <-gresults_p$Total

Scenario_var="Business-as-Usual Scenario"

# extra stupid steps becuase different facets
F_2030_line<-data.frame(ymin=0,ymax=val_2030_f,x=2030,
                        SectorReduced=factor("Freight Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
F_2040_line<-data.frame(ymin=0,ymax=val_2040_f,x=2040,
                        SectorReduced=factor("Freight Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
F_2050_line<-data.frame(ymin=0,ymax=val_2050_f,x=2050,
                        SectorReduced=factor("Freight Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
F_2060_line<-data.frame(ymin=0,ymax=val_2060_f,x=2060,
                        SectorReduced=factor("Freight Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
P_2030_line<-data.frame(ymin=0,ymax=val_2030_p,x=2030,
                        SectorReduced=factor("Passenger Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
P_2040_line<-data.frame(ymin=0,ymax=val_2040_p,x=2040,
                        SectorReduced=factor("Passenger Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
P_2050_line<-data.frame(ymin=0,ymax=val_2050_p,x=2050,
                        SectorReduced=factor("Passenger Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)
P_2060_line<-data.frame(ymin=0,ymax=val_2060_p,x=2060,
                        SectorReduced=factor("Passenger Emissions (TTW)",levels=c("Passenger Emissions (TTW)","Freight Emissions (TTW)")),
                        Scenario=Scenario_var)

# Plot the figure
textsize=3.2

Fig <- ggplot(gresults,aes(x=Year,y=Value/10^15))+
  labs(y=expression("Tank-to-Wheel CO"[2]*" emissions (gigatonnes)"),x=NULL)+
  geom_area(aes(fill=Scope))+
  #faceted lines freight
  geom_segment(data=F_2030_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=F_2030_line,aes(x = 2030, y =ymax/10^15),size=0.5) +
  geom_text(data=F_2030_line,aes(x = 2027.2, y =ymax/10^15+.6,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  geom_segment(data=F_2040_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=F_2040_line,aes(x = 2040, y =ymax/10^15),size=0.5) +
  geom_text(data=F_2040_line,aes(x = 2037.2, y =ymax/10^15+.60,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  geom_segment(data=F_2050_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=F_2050_line,aes(x = 2050, y =ymax/10^15),size=0.5) +
  geom_text(data=F_2050_line,aes(x = 2047.2, y =ymax/10^15+.60,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  geom_segment(data=F_2060_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=F_2060_line,aes(x = 2060, y =ymax/10^15),size=0.5) +
  geom_text(data=F_2060_line,aes(x = 2057.2, y =ymax/10^15+.60,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  #faceted lines pax
  geom_segment(data=P_2030_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.5),show_guide=F)+
  geom_point(data=P_2030_line,aes(x = 2030, y =ymax/10^15),size=0.5) +
  geom_text(data=P_2030_line,aes(x = 2027.2, y =ymax/10^15+.4,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  geom_segment(data=P_2040_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=P_2040_line,aes(x = 2040, y =ymax/10^15),size=0.5) +
  geom_text(data=P_2040_line,aes(x = 2037.5, y =ymax/10^15+.6,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  geom_segment(data=P_2050_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=P_2050_line,aes(x = 2050, y =ymax/10^15),size=0.5) +
  geom_text(data=P_2050_line,aes(x = 2047.2, y =ymax/10^15+.6,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  geom_segment(data=P_2060_line,aes(x=x,xend=x,y=ymax/10^15,yend=ymax/10^15+.75),show_guide=F)+
  geom_point(data=P_2060_line,aes(x = 2060, y =ymax/10^15),size=0.5) +
  geom_text(data=P_2060_line,aes(x = 2057.2, y =ymax/10^15+.6,label = paste(round(ymax/10^15,1),"Gt")),size = textsize,color="#003e7e") +
  #faceted percentages
  #facet_nested(~Scenario + SectorReduced,scales="free", space = "free_y")+ 
  facet_wrap(~Scenario + SectorReduced,scales="free_y")+ 
  theme_classic()+ scale_fill_manual(values=c("#2E6AE7","#EB7FFA","#D02A39","#E7A300","#008F00"))+
  scale_y_continuous(expand=c(0,0),limits=c(0,6.1))+
  #scale_x_continuous(expand=c(0,0),limits=c(BaseYear,EndYear+3))+
  scale_x_continuous(expand=c(0,0),limits=c(2022,2062.2),breaks=c(2022,seq(2030,2060,10)))+
  theme(legend.position = "bottom",legend.title = element_blank(), 
        panel.background = element_rect(fill = "#f5f7fa"), #plot.background = element_rect(fill = "grey"),
        text = element_text(family = "Noto Sans"), 
        # panel.grid.major.y=element_line(color="#6e7584", size = 0.05),
        axis.text=element_text(size=7, color="#424d5c"), 
        axis.title=element_text(size=7, color="#424d5c",face="bold"),
        legend.text=element_text(size=7, color="#424d5c"),
        strip.text = element_text(hjust = 0, color="#003e7e"), strip.background = element_rect(color = "#f5f7fa", fill = "#f5f7fa"))

plot(Fig)

# Save to SVG
ggsave(paste0("area_chart.svg"), plot = Fig,dpi=300,
       scale = 1, width = Width1x1, height = Height1x2, units = c("cm"))