my $s = $ENV{CHALK_NO_SUCH} // "key=val"; my ($k, $v) = $s =~ /(\w+)=(\w+)/; $s =~ /(?<k>\w+)=/; print "$k $v $+{k}\n";
