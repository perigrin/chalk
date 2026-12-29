# a test narrows a field
# runs: | 1
use v5.44;
use experimental 'class';
class User {
    field $name :param = undef;
    method loud {
        return 'nobody' if !defined $name;
        #: $name  Str
        return uc $name;
    }
}
my $got = User->new(@ARGV ? (name => 'ann') : ())->loud;
