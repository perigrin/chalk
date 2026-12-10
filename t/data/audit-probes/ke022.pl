our $Y = 'ab'; sub h { local $Y = 'cd'; for ($Y) { s/c/C/; print "$Y " } } h(); print "$Y\n";
