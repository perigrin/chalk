sub g { for (@_) { s/a/A/; print "$_[0] " } } my @a = ('ab'); g(@a); print "$a[0]\n";
