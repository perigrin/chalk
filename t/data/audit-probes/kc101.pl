my $s = $ENV{CHALK_NO_SUCH} // 'a'; my @o; push @o, $s++ while length($s) < 2; print scalar(@o), " $o[-1] $s\n";
