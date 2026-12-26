select *
from PortfolioProject1..CovidDeaths
ORDER BY 3,4

select location, date, population, total_cases, new_cases, total_deaths
from PortfolioProject1..CovidDeaths
order by 1,2

-- total cases vs total deaths // likelihood of dying in your country till 2021 april
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as death_percentage
from PortfolioProject1..CovidDeaths
where location = 'India'
order by 1,2

-- total cases vs population // likelihood of getting covid in your country till 2021 april
select location, date, total_cases, population, (total_cases/population)*100 as covid_percentage
from PortfolioProject1..CovidDeaths
where location = 'India'
order by 1,2

-- countries having highest infection rate counts 
select location, population, MAX(total_cases) as highest_infection_count, (MAX(total_cases)/population)*100 as rate_of_infection
from PortfolioProject1..CovidDeaths
where continent is not null
group by location, population
order by rate_of_infection desc

-- countries having highest infection rate counts 
select location, population, MAX(cast(total_deaths as int)) as countrywise_death_count, (MAX(cast(total_deaths as int))/population)*100 as countrywise_death_percent
from PortfolioProject1..CovidDeaths
where continent is not null
group by location, population
order by countrywise_death_percent desc

-- continents wise highest_death_count
select location, MAX(cast(total_deaths as int)) as countinentwise_death_count
from PortfolioProject1..CovidDeaths
where continent is null
group by location
order by countinentwise_death_count desc]

-- GLOBAL

-- daily death count vs new cases

select date, sum(new_cases) as global_total_cases, sum(cast(new_deaths as int)) as global_total_deaths, (sum(cast(new_deaths as int))/sum(new_cases))*100 as global_death_percentage
from PortfolioProject1..CovidDeaths
where continent is not null
group by date
order by global_death_percentage desc

-- global cases vs deaths

select sum(new_cases) as global_total_cases, sum(cast(new_deaths as int)) as global_total_deaths, (sum(cast(new_deaths as int))/sum(new_cases))*100 as global_death_percentage
from PortfolioProject1..CovidDeaths
where continent is not null
order by global_death_percentage desc

-- cases vs vaccination

select d.continent, d.location, d.date, d.population, v.new_vaccinations, 
sum(convert(int, v.new_vaccinations)) over (partition by d.location order by d.location, d.date) as cummulative_vaccination_count
from PortfolioProject1..CovidDeaths as d
join PortfolioProject1..CovidVaccinations as v
	on d.location = v.location
		and d.date = v.date
where d.continent is not null
order by 2,3

-- cte to find population vs vaccination 

with pop_vaccinated (continent, location, date, population, new_vaccinations, cummulative_vaccination_count)
as 
(
select d.continent, d.location, d.date, d.population, v.new_vaccinations, 
sum(convert(int, v.new_vaccinations)) over (partition by d.location order by d.location, d.date) as cummulative_vaccination_count
from PortfolioProject1..CovidDeaths as d
join PortfolioProject1..CovidVaccinations as v
	on d.location = v.location
		and d.date = v.date
where d.continent is not null
-- order by 2,3
)

select *, (cummulative_vaccination_count/population)*100 as cummulative_vaccination_percentage
from pop_vaccinated

-- temp_table to find population vs vaccination 

drop table if exists #cummulative_vaccination_percentage
create table #cummulative_vaccination_percentage
(
	continent nvarchar (255),
	location nvarchar (255),
	date datetime,
	population numeric,
	new_vaccinations numeric,
	cummulative_vaccination_count numeric
)
Insert into #cummulative_vaccination_percentage
select d.continent, d.location, d.date, d.population, v.new_vaccinations, 
sum(convert(int, v.new_vaccinations)) over (partition by d.location order by d.location, d.date) as cummulative_vaccination_count
from PortfolioProject1..CovidDeaths as d
join PortfolioProject1..CovidVaccinations as v
	on d.location = v.location
		and d.date = v.date
where d.continent is not null
-- order by 2,3
select *, (cummulative_vaccination_count/population)*100 as cummulative_vaccination_percentage
from #cummulative_vaccination_percentage

-- cte and temp_table are two ways to do the same thing

-- CREATE VIEWS

CREATE view percentage_cummulative_vaccination as 
select d.continent, d.location, d.date, d.population, v.new_vaccinations, 
sum(convert(int, v.new_vaccinations)) over (partition by d.location order by d.location, d.date) as cummulative_vaccination_count
from PortfolioProject1..CovidDeaths as d
join PortfolioProject1..CovidVaccinations as v
	on d.location = v.location
		and d.date = v.date
where d.continent is not null
-- order by 2,3

select *
from percentage_cummulative_vaccination
