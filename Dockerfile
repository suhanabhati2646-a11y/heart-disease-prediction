
FROM rocker/r-ver:4.4.2

RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages(c('plumber', 'caret'), repos='https://cloud.r-project.org')"

WORKDIR /app

COPY api.R /app/api.R
COPY heart_logistic_model.rds /app/heart_logistic_model.rds

EXPOSE 10000

CMD ["R", "-e", "plumber::pr('api.R') |> plumber::pr_run(host='0.0.0.0', port=as.integer(Sys.getenv('PORT', '10000')))"]
