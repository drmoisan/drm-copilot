"""Preserve legacy imports while the installable discovery runtime owns behavior."""

from drm_harness_discovery.analyzer.pipeline import (
    Analyzer as Analyzer,
)
from drm_harness_discovery.analyzer.pipeline import (
    AnalyzerFileSystem as AnalyzerFileSystem,
)
from drm_harness_discovery.analyzer.pipeline import (
    RealAnalyzerFileSystem as RealAnalyzerFileSystem,
)
from drm_harness_discovery.analyzer.pipeline import (
    run_analyzer as run_analyzer,
)
