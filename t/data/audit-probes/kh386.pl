use feature 'state'; sub f { state $s = "abc"; my $n = ($s =~ tr/a-c/A-C/); return "$n$s" } print f(), f(), "\n";
