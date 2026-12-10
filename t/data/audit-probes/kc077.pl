my %c; $c{$_}++ for split //, ($ENV{CHALK_NO_SUCH} // 'abracadabra'); print join(',', map { "$_$c{$_}" } sort keys %c), "\n";
