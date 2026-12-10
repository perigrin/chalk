my $s = $ENV{CHALK_NO_SUCH} // "a'b"; my $i = ''; if ($s =~ /(\w'\w)/) { ($i = $1) =~ s/'/-/g; } print "$i $s\n";
