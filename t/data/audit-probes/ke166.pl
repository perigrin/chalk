my @l = map { my $s = $_; $s } ('ab'); for my $e (@l, keys %{{ab => 1}}) { $e =~ s/a/A/; print "$e " } print "@l\n";
