sub f { wantarray } my @x = sort { $a cmp $b } (f() ? 'L' : 'S'); print "@x ", (f() ? 'L' : 'S'), "\n";
