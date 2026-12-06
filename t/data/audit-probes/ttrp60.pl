our @ISA; BEGIN { @ISA = ("B") } package B; sub m { "bm" } package main; print main->m, "\n";
