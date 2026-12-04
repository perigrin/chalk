my $s = "\xdf"; print length(uc $s), "\n"; { use feature 'unicode_strings'; print length(uc $s), "\n"; }
