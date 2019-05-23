#!/bin/sh

erl -pa $PWD/ebin/ -pa $PWD/deps/*/ebin -s garmonic -config env/dev -sname garmonic_devel
