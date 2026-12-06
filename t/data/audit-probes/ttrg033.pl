sub f1 { 1 } my %seen; $seen{\&f1}++; $seen{\&f1}++; print scalar(keys %seen), "\n";
