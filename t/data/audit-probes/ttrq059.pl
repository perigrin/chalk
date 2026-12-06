use feature 'state'; sub id { state $next = 1; return $next++ } my @ids = (id(), id(), id()); print "@ids\n";
