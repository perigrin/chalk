use Scalar::Util qw(blessed reftype); my $o = bless [], 'K'; print blessed($o), reftype($o), blessed([]) // "u", "\n";
