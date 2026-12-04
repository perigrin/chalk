my %h = (a=>1,b=>2); my $r = \%h; { delete local $r->{a}; print join(",", sort keys %h), ";"; } print join(",", sort keys %h), "\n";
