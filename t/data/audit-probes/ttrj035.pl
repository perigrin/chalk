my $x = 5; sub o :lvalue { $x } for (o()) { $_++ } print "$x\n";
