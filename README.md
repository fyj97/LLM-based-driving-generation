# LLM-based Driving Generation Code Sample

This repository contains the code sample for the paper: "LLM-based Realistic Safety-Critical Driving Video Generation".

## Prerequisites

Before installing Scenic, ensure you have the following:

- **Python 3.8 or higher**
- **pip** (Python package installer)
- **Git** (for cloning repositories)
- **Carla Simulator** (for running the scenarios)

## Installation

### 1. Install Scenic 2.1

```bash
# Clone the Scenic repository
git clone https://github.com/BerkeleyLearnVerify/Scenic.git
cd Scenic

# Install Scenic in development mode
pip install -e .
```

### 2. Install Additional Dependencies

```bash
# Install Carla Python client
pip install carla

# Install other required packages
pip install numpy matplotlib
```


## Usage

### Running Scenarios

To run a Scenic scenario with Carla simulation, use the following command:

```bash
scenic <scenario_file> --model scenic.simulators.carla.model --simulate
```

### Example: Running Carla Challenge 1

```bash
cd Scenic_Files
scenic xxxxx.scenic --model scenic.simulators.carla.model --simulate
```

### Command Line Options

- `--model scenic.simulators.carla.model`: Specifies the Carla simulator model
- `--simulate`: Runs the scenario in simulation mode
- `--timeout <seconds>`: Sets a timeout for the simulation
- `--verbose`: Enables verbose output
- `--output-dir <path>`: Specifies output directory for results

