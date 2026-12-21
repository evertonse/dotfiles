pushd setup/windows/src/deadlock/
# python3 parse.py current.gi bigego.gi --section GameInfo/ConVars
python3 parse.py current.gi complock.gi
popd

# bash setup/windows/src/deadlock/run.sh
