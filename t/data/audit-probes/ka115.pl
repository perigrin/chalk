my @l = grep { /^a/ } qw(ab ba ac); my ($first) = grep { /c$/ } @l; print "@l $first\n";
