import '../year.just'

src_fmt  := "day{d}.py"
template := "../shared/python/template.py"
run_cmd  := "python3 {src}"
test_cmd := 'python3 -m unittest discover -s . || { rc=$?; (( rc == 5 )) || exit "$rc"; }'
