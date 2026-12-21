# Installation des packages 

if(!require("FactoMineR")){ install.packages("FactoMineR") ; library("FactoMineR")}
if(!require("factoextra")){ install.packages("factoextra") ; library("factoextra")}


# tracks

tracks <- read.csv("high_popularity_spotify_data.csv",
                   header = TRUE,
                   sep = ",",
                   dec = ".",
                   stringsAsFactors = FALSE)

# Sélection des variables musicales
variables_musicales <- c(
  "danceability",
  "energy",
  "loudness",
  "speechiness",
  "acousticness",
  "instrumentalness",
  "liveness",
  "valence",
  "tempo",
  "duration_ms"
)

# Création du tableau destiné à l'ACP
tracks_acp <- tracks[, variables_musicales]

# On réalise l'ACP 

res_acp <- PCA(
  tracks_acp,
  scale.unit = TRUE,
  graph = FALSE
)

fviz_eig(res_acp) ## On conserve deux axes (règle du coude)

fviz_pca_var(res_acp, col.var = "contrib")


## On lance la CAH 

# Récupération des coordonnées des morceaux sur les deux axes
coord <- res_acp$ind$coord[, 1:2]

# Calcul des distances euclidiennes
distances <- dist(coord, method = "euclidean")

# CAH avec la méthode de Ward
cah <- hclust(distances, method = "ward.D2")

# Affichage du dendrogramme
plot(
  cah,
  labels = FALSE,
  hang = -1,
  main = "CAH des morceaux sur les deux premiers axes",
  xlab = "Morceaux",
  ylab = "Distance"
)

## On determine le nombre de classes avec un élaguage 
elaguage<-function(cah,d_coord){
  inertie_inter<-numeric(50)
  n<-dim(tracks)[1]
  xg<-colMeans(d_coord)
  for (i in 1:50){
    classes<-cutree(cah, k=i)
    centre<- aggregate(d_coord, by = list(classes), FUN = mean)[, -1]
    ni<-as.vector(table(classes))
    diff_centre <- sweep(centre, 2, xg, FUN = "-")
    d2 <- rowSums(diff_centre^2)
    inertie_inter[i] <- sum(ni * d2)
  }
  return(inertie_inter)
}

iner_inter_totale<-elaguage(cah,coord)
plot(iner_inter_totale)

## On retient 10 classes 

clusters <- cutree(cah, k = 10)

fviz_cluster(
  list(data = coord, cluster = clusters),
  geom = "point",
  ellipse.type = "convex",
  show.clust.cent = TRUE,
  main = "Clusters musicaux sur le plan ACP"
)

## On commence la recommendation

tracks_reco <- tracks[as.integer(rownames(tracks_acp)), ]

tracks_reco$cluster <- clusters

recommander_morceaux <- function(titre, n = 10) {
  
  # Rechercher le morceau de référence
  reference <- which(tracks_reco$track_name == titre)
  
  if (length(reference) == 0) {
    stop("Morceau introuvable dans le dataset.")
  }
  
  # Si le titre apparaît plusieurs fois, prendre la première occurrence
  reference <- reference[1]
  
  # Récupérer le cluster du morceau
  cluster_ref <- tracks_reco$cluster[reference]
  
  # Sélectionner les morceaux du même cluster
  candidats <- which(tracks_reco$cluster == cluster_ref & tracks_reco$track_name!=titre)
  
  # Exclure le morceau de référence
  candidats <- setdiff(candidats, reference)
  
  # Calculer les distances dans le plan ACP
  distances <- sqrt(
    rowSums(
      (coord[candidats, , drop = FALSE] -
         matrix(
           coord[reference, ],
           nrow = length(candidats),
           ncol = ncol(coord),
           byrow = TRUE
         ))^2
    )
  )
  
  # Trier les candidats du plus proche au plus éloigné
  ordre <- order(distances)
  
  # Garder les n meilleurs candidats
  meilleurs <- candidats[ordre][
    seq_len(min(n, length(candidats)))
  ]
  
  # Retourner les informations utiles
  tracks_reco[
    meilleurs,
    c("track_name", "track_artist", "cluster"),
    drop = FALSE
  ]
}

if(!require("jsonlite")){ install.packages("jsonlite") ; library("jsonlite")}

export_df <- data.frame(
  id = seq_len(nrow(tracks_reco)),
  dim1 = round(coord[, 1], 4),
  dim2 = round(coord[, 2], 4),
  cluster = tracks_reco$cluster,
  titre = tracks_reco$track_name,
  artiste = tracks_reco$track_artist
)

write_json(export_df, "clusters_spotify.json", pretty = FALSE)