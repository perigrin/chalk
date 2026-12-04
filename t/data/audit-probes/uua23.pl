my $s = "\xe9"; print uc($s) eq "\xc9" ? "u" : "b", "\n"; { use feature 'unicode_strings'; print uc($s) eq "\xc9" ? "u" : "b", "\n"; }
