my $s = $ENV{CHALK_NO_SUCH} // "  Trim Me  "; (my $t = $s) =~ s/^\s+|\s+$//g; print "[", lc($t) . "!" x 2, "][", join("|", reverse split / /, $t), "]\n";
