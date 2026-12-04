sub f { scalar caller } package Q; sub g { main::f() } package main; print Q::g(), "\n";
