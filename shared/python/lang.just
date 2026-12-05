import '../year.just'

export PYTHONPATH := clean(justfile_directory() + "/../shared/python") + if env("PYTHONPATH", "") != "" { ":" + env("PYTHONPATH", "") } else { "" }
src_fmt  := "day{d}.py"
inp_fmt  := "day{d}.txt"
template := "../shared/python/template.py"
run_cmd  := "python3 {src}"
test_cmd := 'python3 -m unittest discover -s . || { rc=$?; (( rc == 5 )) || exit "$rc"; }'
