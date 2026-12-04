my $x = "a"; sub inc { $_[0] .= "!" } inc($x =~ s/z/y/r); print "$x\n";
