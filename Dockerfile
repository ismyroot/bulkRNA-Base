# bulkRNA / 公共基础层（bulk-rna-base）：基于 bulkrna-base:V1.1.1 迭代，
# 添加 tidyverse 元包支持，使 library(tidyverse) 可直接加载。
# 保留 CRAN 子包 + 生存基础 survival + 报告与常用作图扩展。
# 另含最小 Bioconductor 切片：**preprocessCore**、**sva**（GEO 芯片去批次 Quarto：ComBat + 分位数归一化），与 R 4.4.x → **Bioconductor 3.20** 对齐（同 bulkrna-Bioc / bulkrna-WGCNA）。
# knitr + rmarkdown 用 install.packages 与基础镜像 R 及 CRAN 解析一致；其余包用 remotes::install_version 固定版本。
# 系统依赖与 ggplot-Plotting 对齐，便于 kableExtra / Hmisc / Cairo 等编译与绘图；gfortran 供部分 Bioc 包源码编译。
#
# 构建示例：
#   cd /home/ubuntu/zhaoyiran/TOOL-Dockerfile/bulkRNA/bulkrna-Base
#   docker build -t quay.io/1733295510/bulkrna-base:V1.1.2 .

FROM quay.io/1733295510/bulkrna-base:V1.1.1

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="bulkRNA-Base"
LABEL org.opencontainers.image.description="Bulk RNA common CRAN stack: tidyverse meta-package, ggplot2, tables, knitr, rmarkdown, survival; pins per docker_version.txt."

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

ARG R_INSTALL_NCPUS=4
ENV R_INSTALL_NCPUS=${R_INSTALL_NCPUS}

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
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
    libharfbuzz-dev \
    libfribidi-dev \
    libxml2-dev \
 && rm -rf /var/lib/apt/lists/*

# 安装 tidyverse 元包（基础镜像已含各组件，此处安装元包本身以支持 library(tidyverse)）
RUN R -e "install.packages('tidyverse', repos = 'https://cloud.r-project.org', ask = FALSE, dependencies = TRUE)" && \
    R -e "suppressPackageStartupMessages({ \
    library(tidyverse); library(data.table); library(survival); \
  }); \
  cat('bulk-rna-base OK: tidyverse', as.character(packageVersion('tidyverse')), \
      ' dplyr', as.character(packageVersion('dplyr')), \
      ' ggplot2', as.character(packageVersion('ggplot2')), \
      ' knitr', as.character(packageVersion('knitr')), \
      ' rmarkdown', as.character(packageVersion('rmarkdown')), \
      ' survival', as.character(packageVersion('survival')), '\n')"

WORKDIR /work