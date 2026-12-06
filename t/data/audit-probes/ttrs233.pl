my %h = (k => 1); my @rf = \(%h); print scalar(@rf), ref($rf[0]), "\n";
