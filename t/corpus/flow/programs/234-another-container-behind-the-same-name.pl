# another container behind the same name
use v5.44;
my $self = { user => { name => 'ann' } };
sub other { $self->{user} = {}; return }
if (defined $self->{user}{name}) {
    #: $self->{user}{name}  Str
    other();
    #~ $self->{user}{name}  Str | Undef
}
