package P; our $v = 3; package main; { package P; print $v; } print $P::v, "\n";
