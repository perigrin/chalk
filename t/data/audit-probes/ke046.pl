our $Y = 'ab'; sub g { $Y .= 'y'; print "$_[0] " } g($Y); print "$Y\n";
