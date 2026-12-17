# Cape Town Airbnb Data Pipeline

An end-to-end data engineering project that ingests, transforms, tests and serves
[Inside Airbnb](https://insideairbnb.com/) data for Cape Town, built solo as a portfolio
project.

## Why this project

Inside Airbnb publishes periodic snapshots of listings, calendar availability and
reviews for cities around the world. The data is messy and changes between snapshots, which makes it a good
test of the skills I want to demonstrate: reproducible ingestion, dimensional modelling,
automated data quality checks and infrastructure as code.

## Goals

- Build a pipeline that runs reliably without manual steps, from raw files to analytics-ready tables
- Practise good engineering habits: Git workflow, automated tests and CI/CD
- Orchestrate the pipeline with scheduling, retries and clear failure handling
- Provision infrastructure with Terraform instead of clicking through a console
- Model the data properly (staging → intermediate → marts) and enforce data quality

## Architecture

| Layer | Tooling |
|---|---|
| Raw storage | AWS S3 |
| Transformation and modelling | dbt |
| Orchestration | _to be confirmed_ |
| Infrastructure as code | Terraform |
| CI | _to be confirmed_ (e.g. GitHub Actions) |
| Warehouse / serving | _to be confirmed_ |

_(Architecture diagram to be added.)_

## Data

- Source: Inside Airbnb, Cape Town (listings, calendar, reviews, neighbourhoods)
- Cadence: periodic snapshots, so the pipeline needs to handle new releases and history

## Planned analytics questions

- How do prices and availability vary by neighbourhood and season?
- Which areas have the highest concentration of listings and host activity?
- How does review activity change over time?

## Roadmap

- [ ] Repo setup, project structure and Git workflow
- [ ] Terraform: S3 buckets and IAM
- [ ] Ingestion: download snapshots and land raw data in S3
- [ ] dbt: staging, intermediate and mart models
- [ ] Data quality tests (dbt tests plus freshness and row-count checks)
- [ ] Orchestration and scheduling
- [ ] CI pipeline (lint, tests, dbt build)
- [ ] Dashboard / serving layer
- [ ] Documentation and write-up

## Author

Muzi Matlou · [GitHub: MatlouE](https://github.com/MatlouE)