sub f1 { 1 } my %seen; $seen{\&f1}++; $seen{main->can("f1")}++; $seen{*f1{CODE}}++; print scalar(keys %seen), "\n";
