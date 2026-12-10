our $Y = 'ab'; sub g { for ($Y) { s/a/A/; return $Y } } print g(), " $Y\n";
