# Modelling HTN Planning as Answer Set Programming

Dieses Repository enthält den Code meiner Bachelorarbeit.

## Voraussetzungen

Python 3.x

pip install clingo

pip install lab //nur für cluster



## Lokale Ausführung


```bash
python scripts/run_pipeline.py <domain.hddl> <problem.hddl> <framework.lp> \
    <domain_output.lp> <problem_output.lp> <primitives.txt> \
    <clingo_output.txt> <orderedtasklist.txt>
```


## Cluster-Ausführung (bwUniCluster)
In experiment.py:

dummy Email anpassen

Benchmark-Suite in SUITE array definieren

```bash
python experiment.py build
```

```bash
python experiment.py start
```


## Output

ASP Dateien:

domain_output.lp

problem_output.lp


Zwischendateien:

primitives.txt

clingo_output.txt


Finaler Output (Liste aller Actions):

orderedtasklist.txt
