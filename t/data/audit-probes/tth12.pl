my $s = "aXbXc"; my @p; while ($s =~ /X/g) { push @p, "$-[0]-$+[0]:$`|$&|$'" } print "@p\n";
