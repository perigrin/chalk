our $Y = 'ab'; sub g { local $Y = $Y; $Y =~ s/a/A/; print "$Y " } g(); print "$Y\n";
