my @a = (1, 2); my @rf = \(@a); print scalar(@rf), ref($rf[0]), "\n";
