my $x = $ENV{CHALK_NO_SUCH} // 3; my $s = $x > 2 ? 'big' : $x > 1 ? 'mid' : 'small'; print "$s\n";
