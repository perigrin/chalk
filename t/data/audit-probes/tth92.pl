my %h = (a => 1); my $s = <<EOT; print $s; print lc(<<A), uc(<<B);
key $h{a} @{[ map { $_ * 2 } 1..3 ]}
EOT
AbC
A
dEf
B
