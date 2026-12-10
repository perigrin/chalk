my %h = (a => { b => 1, c => 2 }); my $x = delete $h{a}{b}; print "$x ", join(',', keys %{ $h{a} }), "\n";
