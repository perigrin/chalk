my $s = "\xe9"; print $s =~ /\w/ ? "w" : "n", "\n"; { use feature 'unicode_strings'; print $s =~ /\w/ ? "w" : "n", "\n"; }
