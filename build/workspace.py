"""Where the papercuts workspace lives (papercuts/, smt_ec/, runs/, results/): $PAPERCUTS_WORKSPACE.

Only the problem-building tools in build/ need it; the agent harness does not.
"""
import os

WORKSPACE = os.environ.get("PAPERCUTS_WORKSPACE")
if not WORKSPACE or not os.path.isdir(os.path.join(WORKSPACE, "papercuts")):
    raise SystemExit("set PAPERCUTS_WORKSPACE to the directory holding papercuts/, smt_ec/ and runs/")
