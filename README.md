<div align="center">


  # Spotify Recommender 🎵

  **Discover similar tracks using audio features and clustering.**

  A music recommendation system built in R using Principal Component Analysis (PCA) and Hierarchical Clustering (HCA).

  <p>
    <img src="https://img.shields.io/badge/Language-R-276DC3?logo=r&logoColor=white" alt="Language: R" />
    <img src="https://img.shields.io/badge/Analysis-PCA%20%2B%20HCA-bd93f9" alt="Analysis: PCA + HCA" />
    <img src="https://img.shields.io/badge/Dataset-Spotify-1DB954?logo=spotify&logoColor=white" alt="Dataset: Spotify" />
  </p>

</div>

---

## Features

- **Audio feature analysis** — Analyze 10 numerical Spotify audio features (danceability, energy, loudness, tempo, valence, etc.).
- **Dimensionality reduction** — Project tracks onto the first two principal components using PCA.
- **Clustering** — Group similar tracks into 10 distinct clusters using Ward's hierarchical clustering (`ward.D2`).
- **Track recommendation** — Return the 10 closest tracks within the same cluster based on Euclidean distance.
- **Interactive web export** — Export clustered coordinates to JSON (`clusters_spotify.json`) for interactive exploration in the browser.

## Installation

### Requirements

- R (4.x recommended)
- RStudio (optional, recommended)

### 1. Clone the repository

```bash
git clone https://github.com/matteopedico1423/SpotifyRecommender.git Spotify_reco
cd Spotify_reco
```
