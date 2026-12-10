my %h = (ab => 1); my @o = map { (my $k = $_) =~ s/a/A/; $k } keys %h; print "@o\n";
