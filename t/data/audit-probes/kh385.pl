use feature 'state'; sub f { state $s = "aaa"; $s =~ s/a/b/; return $s } print f(), f(), "\n";
