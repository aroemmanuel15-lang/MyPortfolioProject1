
Select *
From [Portfolio project]..CovidDeaths
Where continent is not null
Order by 3,4

-- select data we are going to be using

Select location, date, total_cases, new_cases, total_deaths,population
From [Portfolio project]..CovidDeaths
Where continent is not null
Order by 1,2


-- looking at Total Cases vs Total Deaths
-- Shows the likelihood of dying if you contract covid in your country

Select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From [Portfolio project]..CovidDeaths
Where location like '%state%'
Order by 1,2


-- Looking at Total Cases vs Population
-- Shows what percentage of population got covid

Select location, date, Population, total_cases, (total_deaths/population)*100 as DeathPercentage
From [Portfolio project]..CovidDeaths
Where location like '%state%'
Order by 1,2


-- Looking at Countries with Highest Infection Rate compared to Population

Select location, Population, MAX(total_cases) as Highestinfectioncount, MAX(total_deaths/population)*100 as PercentPopulationInfected
From [Portfolio project]..CovidDeaths
Group by location, population 
Order by PercentPopulationInfected desc


-- Showing the countries with Highest Death Count per Population


Select location, MAX(cast(total_deaths as int)) as TotalDeathsCount
From [Portfolio project]..CovidDeaths
Where continent is not null
Group by location
Order by TotalDeathsCount desc

-- Let's break things down by Continent

Select continent, MAX(cast(total_deaths as int)) as TotalDeathsCount
From [Portfolio project]..CovidDeaths
Where continent is not null
Group by continent
Order by TotalDeathsCount desc


-- Showing Continent with the highest death count per Population

Select continent, MAX(cast(total_deaths as int)) as TotalDeathsCount
From [Portfolio project]..CovidDeaths
Where continent is not null
Group by continent
Order by TotalDeathsCount desc



-- Global Numbers

Select SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_death, SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
From [Portfolio project]..CovidDeaths
--Where location like '%state%'
Where continent is not null
--Group by date
Order by 1,2



-- Looking at Total Population vs Vaccinations


Select dea.continent, dea.location,dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location,
dea.date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/Population)*100
From [Portfolio project]..CovidDeaths dea
Join [Portfolio project]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date 
Where dea.continent is not null
Order by 1,2,3


-- CTEs

WITH PopvsVac (continent,location,date,Population, new_vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location,dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location,
dea.date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/Population)*100
From [Portfolio project]..CovidDeaths dea
Join [Portfolio project]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date 
Where dea.continent is not null
--Order by 1,2,3
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac


-- Temp Tables

Drop table if exists #PercentPopulationVaccinated
Create table #PercentPopulationVaccinated
(
continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated

Select dea.continent, dea.location,dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location,
dea.date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/Population)*100
From [Portfolio project]..CovidDeaths dea
Join [Portfolio project]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date 
Where dea.continent is not null
-- Order by 1,2,3

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated



-- Creating View to store data for Visualization

Create View PercentPopulationVaccinated as
Select dea.continent, dea.location,dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location,
dea.date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/Population)*100
From [Portfolio project]..CovidDeaths dea
Join [Portfolio project]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date 
Where dea.continent is not null
-- Order by 1,2,3

Select *
From  PercentPopulationVaccinated