sub fo { die "no\n" if $_[0] eq 'x'; return ('n', $_[0]) } my @t = grep { ((eval { fo($_) })[1] // '$') =~ /\A[@%]\z/ } qw(@ x % $); print "@t\n";
