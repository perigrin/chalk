my @a = ('ab'); sub g { $a[0] = 'Q'; print "$_[0] " } g($a[0]); print "$a[0]\n";
