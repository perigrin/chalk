print STDOUT "a"; print STDERR "e"; print {*STDOUT} "b"; print { \*STDOUT } "c\n";
