my $s = "aXbXc"; my @p; push @p, pos($s) while $s =~ /X/g; print "@p\n";
