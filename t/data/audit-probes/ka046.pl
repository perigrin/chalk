package P { sub mk { "mk:" . shift } } package main; my $cl = $ENV{CHALK_NO_SUCH} // "P"; print $cl->mk, "\n";
