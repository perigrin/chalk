our @a = (1,2,3); { delete local $a[2]; print scalar(@a), ";"; } print scalar(@a), "\n";
