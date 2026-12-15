```markdown
# Rethinking Demolition Plans to Fight Neighborhood Blight in Shrinking Cities

This repository contains the NetLogo agent-based models and supporting spatial data associated with the following publication:

> Yin, L., Yin, F., & Silverman, R. M. (2024). *Rethinking demolition plans to fight neighborhood blight in shrinking cities: Applying agent-based policy simulations.* **Cities, 150**, Article 105035.  
> https://doi.org/10.1016/j.cities.2024.105035

## Overview

This project uses a spatially explicit agent-based modeling (ABM) framework to examine alternative demolition and neighborhood-revitalization policies in Buffalo, New York. The model represents interactions between household agents, neighborhood conditions, property abandonment, and municipal demolition decisions.

The policy-simulation model evaluates four demolition strategies:

1. **Random demolition**
2. **Targeted demolition** in areas with high abandonment density and near public-interest amenities
3. **Targeted demolition** in areas with high abandonment density and near commercial corridors
4. **Targeted demolition** in areas with high abandonment density and high owner-occupied housing rates

## Demonstration

The animation below illustrates the agent-based simulation environment and model dynamics.

<p align="center">
  <img src="assets/2024_Buffalo_abm.gif"
       alt="Animated demonstration of the Buffalo demolition policy agent-based model"
       width="850">
</p>

## Repository Structure

```text
.
├── assets/
│   └── 2024_Buffalo_abm.gif
├── model_file/
│   ├── 1428_environment_patches_2000feet_simulation_noheader.txt
│   ├── 20230425_final_v1.1_TRAIN_2003_2010.nlogo
│   ├── 20230425_final_v2.1_TEST_2011_2013.nlogo
│   └── 20230425_mdl_v3.1_SIMULATION_2007_2013.nlogo
└── README.md
```

## Files

### 1. Environmental and ground-truth data

**`model_file/1428_environment_patches_2000feet_simulation_noheader.txt`**

This text file contains the GIS-based environmental data used to initialize the building environment in the agent-based model. It also includes ground-truth information on property abandonment and demolition.

> **Important:** Do **not** rename this file. The NetLogo models reference this filename directly and may not run correctly if the filename is changed.

### 2. Training model

**`model_file/20230425_final_v1.1_TRAIN_2003_2010.nlogo`**

This NetLogo model simulates abandonment and demolition processes from **2003 to 2010**. It was used for model training and calibration.

### 3. Testing and validation model

**`model_file/20230425_final_v2.1_TEST_2011_2013.nlogo`**

This NetLogo model simulates abandonment and demolition processes from **2011 to 2013**. It was used for model testing and validation.

### 4. Policy-simulation model

**`model_file/20230425_mdl_v3.1_SIMULATION_2007_2013.nlogo`**

This NetLogo model simulates the effects of alternative demolition policies from **2007 to 2013**. Users can compare the four demolition-policy scenarios described above.

## Model Description

### Agents

The model includes two primary agent types:

- **Household agents:** Each residential parcel is represented as a household agent. Household agents assess satisfaction or dissatisfaction based on site attributes and neighborhood characteristics.
- **City agent:** The city agent makes decisions about demolishing abandoned properties.

During the training and testing periods, the city agent follows observed real-world demolition decisions based on municipal demolition-list data. During policy simulations, the city agent applies one of the alternative demolition strategies defined in the model.

### Environment

Agents interact in a geographically explicit environment represented by a **60 × 60-foot grid**, approximately corresponding to the average size of residential parcels in the study area.

The environmental system includes:

- Building and parcel attributes;
- Neighborhood characteristics;
- Property abandonment status;
- Demolition status; and
- Spatial relationships among properties and neighborhood features.

Each residential parcel has one status at a given time step. The model represents the abandonment process by updating parcel conditions over time.

## Data and Modeling Periods

The models use different historical periods for model development and evaluation:

| Purpose | Period |
|---|---:|
| Initial model setup | 2003 |
| Training and calibration | 2004–2010 |
| Testing and validation | 2011–2013 |
| Policy simulation | 2007–2013 |

For the 2004–2010 training period, the study area experienced **2,913 abandoned houses**. The model represents this process using **583 simulation steps**, with five properties becoming abandoned at each step, until the simulated number of abandoned properties matches the observed total.

## Requirements

To run the models, install [NetLogo](https://ccl.northwestern.edu/netlogo/).

1. Download or clone this repository:

   ```bash
   git clone https://github.com/<your-github-username>/<repository-name>.git
   ```

2. Keep all files in the `model_file/` directory together.

3. Do not rename:

   ```text
   1428_environment_patches_2000feet_simulation_noheader.txt
   ```

4. Open one of the `.nlogo` files using NetLogo.

> **Note:** The models are intended to run in the NetLogo desktop application. Compatibility with NetLogo Web has not been tested.

## How to Run the Model

### Training model: 2003–2010

Open:

```text
model_file/20230425_final_v1.1_TRAIN_2003_2010.nlogo
```

### Testing model: 2011–2013

Open:

```text
model_file/20230425_final_v2.1_TEST_2011_2013.nlogo
```

### Policy-simulation model: 2007–2013

Open:

```text
model_file/20230425_mdl_v3.1_SIMULATION_2007_2013.nlogo
```

Use the NetLogo interface controls in the following sequence:

1. **Setup**  
   Loads the GIS-based environment for the study area.

2. **Aban Demo 2003**  
   Initializes the observed abandonment and demolition conditions for 2003, the beginning of the modeling period.

3. **Initialize HH Satisfaction**  
   Initializes household satisfaction levels based on parcel and neighborhood characteristics.

4. **Go**  
   Runs the simulation.

For the policy-simulation model, select or configure the desired demolition-policy scenario before running the model.

## Things to Try

Suggested uses of the policy-simulation model include:

- Compare random demolition with targeted demolition strategies.
- Examine how alternative demolition strategies influence the spatial distribution of abandonment.
- Explore the role of public-interest amenities, commercial corridors, and owner-occupied housing in demolition targeting.
- Modify model parameters to examine the sensitivity of neighborhood outcomes to household satisfaction, abandonment, and demolition assumptions.
- Compare simulated outcomes across different policy scenarios.

## Extending the Model

Potential extensions include:

- Applying the framework to other shrinking cities;
- Updating the model with more recent parcel, demolition, and abandonment data;
- Incorporating additional neighborhood characteristics, such as property values, crime, school quality, or public investments;
- Modeling alternative municipal interventions, including rehabilitation, code enforcement, land banking, or vacancy prevention;
- Adding more detailed household characteristics and residential decision-making processes; and
- Comparing model results with additional observed outcomes or policy evaluation data.

## Citation

If you use this model, data structure, or related materials, please cite:

```text
Yin, L., Yin, F., & Silverman, R. M. (2024). Rethinking demolition plans
to fight neighborhood blight in shrinking cities: Applying agent-based policy
simulations. Cities, 150, Article 105035.
https://doi.org/10.1016/j.cities.2024.105035
```

## License

Please add a license before distributing or reusing this repository. For an open-source research model, common options include:

- [MIT License](https://choosealicense.com/licenses/mit/) for permissive reuse;
- [BSD 3-Clause License](https://choosealicense.com/licenses/bsd-3-clause/) for permissive reuse with attribution conditions; or
- [GNU GPLv3](https://choosealicense.com/licenses/gpl-3.0/) if derivative works should also remain open source.

## Contact

For questions about the model or the associated publication, please contact:

**Fuzhen Yin**  
[Add your institutional email or professional website]
```

A few recommendations before publishing:

- Add a `LICENSE` file after choosing a license.
- Add a `CITATION.cff` file so GitHub can automatically display citation information.
- Test the workflow by downloading the repository into a new folder and running each `.nlogo` file without changing any paths.
- If you know the NetLogo version used to build the model, add it under **Requirements**.
