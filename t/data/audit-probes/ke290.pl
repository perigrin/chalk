our $Y = 'ab'; sub g { local $Y; $Y .= 'z'; for (1, 2) { $Y .= $_; print "$Y " } } g(); print "$Y\n";
