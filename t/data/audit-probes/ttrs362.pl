eval { die "ab\n" }; (my $e = $@) =~ s/\n//; print "<$e>\n";
