# bulkRNA / 公共基础层（bulk-rna-base）：`bulkRNA_image_plan.md` 第一节。
# 不装 tidyverse 元包；CRAN 子包 + 生存基础 survival + 报告与常用作图扩展。
# 另含最小 Bioconductor 切片：**preprocessCore**、**sva**（GEO 芯片去批次 Quarto：ComBat + 分位数归一化），与 R 4.4.x → **Bioconductor 3.20** 对齐（同 bulkrna-Bioc / bulkrna-WGCNA）。
# 版本对齐仓库根目录 docker_version.txt；knitr + rmarkdown 用 install.packages 与基础镜像 R 及 CRAN 解析一致；其余包用 remotes::install_version 固定版本。
# 系统依赖与 ggplot-Plotting 对齐，便于 kableExtra / Hmisc / Cairo 等编译与绘图；gfortran 供部分 Bioc 包源码编译。
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/bulkRNA/bulkrna-Base
#   docker build -t quay.io/1733295510/bulk-rna-base:v1 .

FROM quay.io/1733295510/base-image:V1.1

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="bulkRNA-Base"
LABEL org.opencontainers.image.description="Bulk RNA common stack: CRAN (ggplot2, dplyr, knitr, rmarkdown, survival, …) + Bioc preprocessCore/sva for batch correction; pins per docker_version.txt."

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

ARG R_INSTALL_NCPUS=4
ENV R_INSTALL_NCPUS=${R_INSTALL_NCPUS}

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    gfortran \
    cmake \
    libcairo2-dev \
    libcurl4-openssl-dev \
    libfontconfig1-dev \
    libfreetype6-dev \
    libjpeg-dev \
    libpng-dev \
    libssl-dev \
    libtiff5-dev \
    libuv1-dev \
    zlib1g-dev \
 && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages('remotes', repos = 'https://cloud.r-project.org', ask = FALSE)" && \
    R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- 'https://cloud.r-project.org'; \
  install.packages(c('knitr', 'rmarkdown'), repos = repos, ask = FALSE); \
  remotes::install_version('stringi', '1.8.7', repos = repos, upgrade = 'never'); \
  remotes::install_version('data.table', '1.17.6', repos = repos, upgrade = 'never'); \
  remotes::install_version('dplyr', '1.1.4', repos = repos, upgrade = 'never'); \
  remotes::install_version('tidyr', '1.3.1', repos = repos, upgrade = 'never'); \
  remotes::install_version('readr', '2.1.5', repos = repos, upgrade = 'never'); \
  remotes::install_version('tibble', '3.3.0', repos = repos, upgrade = 'never'); \
  remotes::install_version('stringr', '1.6.0', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggplot2', '4.0.1', repos = repos, upgrade = 'never'); \
  remotes::install_version('patchwork', '1.3.2', repos = repos, upgrade = 'never'); \
  remotes::install_version('scales', '1.4.0', repos = repos, upgrade = 'never'); \
  remotes::install_version('RColorBrewer', '1.1-3', repos = repos, upgrade = 'never'); \
  remotes::install_version('reshape2', '1.4.5', repos = repos, upgrade = 'never'); \
  remotes::install_version('pheatmap', '1.0.13', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggrepel', '0.9.6', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggridges', '0.5.7', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggsci', '4.1.0', repos = repos, upgrade = 'never'); \
  remotes::install_version('kableExtra', '1.4.0', repos = repos, upgrade = 'never'); \
  remotes::install_version('Hmisc', '5.2-4', repos = repos, upgrade = 'never'); \
  remotes::install_version('magrittr', '2.0.4', repos = repos, upgrade = 'never'); \
  remotes::install_version('markdown', '2.0', repos = repos, upgrade = 'never'); \
  remotes::install_version('survival', '3.8-6', repos = repos, upgrade = 'never'); \
  remotes::install_version('corrplot', '0.95', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggcorrplot', '0.1.4.1', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggpubr', '0.6.3', repos = repos, upgrade = 'never'); \
  remotes::install_version('rstatix', '0.7.3', repos = repos, upgrade = 'never'); \
  remotes::install_version('ggVennDiagram', '1.5.7', repos = repos, upgrade = 'never'); \
  remotes::install_version('gridExtra', '2.3', repos = repos, upgrade = 'never'); \
  remotes::install_version('vcd', '1.4-13', repos = repos, upgrade = 'never')"

RUN R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  remotes::install_version('BiocManager', '1.30.27', repos = 'https://cloud.r-project.org', upgrade = 'never')"

RUN R -e "nc <- suppressWarnings(as.integer(Sys.getenv('R_INSTALL_NCPUS', '4'))); \
  nc <- if (is.na(nc) || nc < 1L) 1L else nc; \
  options(Ncpus = nc); \
  repos <- BiocManager::repositories(version = '3.20'); \
  repos['CRAN'] <- 'https://cloud.r-project.org'; \
  options(repos = repos); \
  BiocManager::install(c('preprocessCore', 'sva'), version = '3.20', ask = FALSE, update = FALSE, Ncpus = nc)"

RUN R -e "suppressPackageStartupMessages({ \
    library(dplyr); library(ggplot2); library(data.table); library(survival); \
    library(preprocessCore); library(sva); \
  }); \
  cat('bulk-rna-base OK: dplyr', as.character(packageVersion('dplyr')), \
      ' ggplot2', as.character(packageVersion('ggplot2')), \
      ' knitr', as.character(packageVersion('knitr')), \
      ' rmarkdown', as.character(packageVersion('rmarkdown')), \
      ' survival', as.character(packageVersion('survival')), \
      ' preprocessCore', as.character(packageVersion('preprocessCore')), \
      ' sva', as.character(packageVersion('sva')), '\n')"

WORKDIR /work
