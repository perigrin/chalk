my $h = {a => 'xy', b => 'zy'}; for my $e (@$h{'a', 'b'}) { $e =~ s/y/Y/; print "$e " } print "$h->{a}\n";
