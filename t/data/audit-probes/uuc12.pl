my %h = (a=>1,b=>2); { my $v = delete local $h{a}; print "$v;", join(",", sort keys %h), ";"; } print join(",", sort keys %h), "\n";
