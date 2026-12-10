my $s = $ENV{CHALK_NO_SUCH} // "ab"; my $x = ""; if ($s =~ /(\w+)/) { (my $t = $1) .= "z"; $x = "$t $1" } print "$x\n";
