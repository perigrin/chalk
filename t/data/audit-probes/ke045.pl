our $Y = 'ab'; sub g { $_[0] .= 'z'; print "$Y " } g($Y); print "$Y\n";
