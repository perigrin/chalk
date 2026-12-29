# a tied handle calls its class
use v5.44;
use feature 'bareword_filehandles';
my $got = 1;
package Handle {
    sub TIEHANDLE { return bless [], shift }
    sub PRINT { $got = $_[1]; return 1 }
    sub READLINE { return [] }
}
tie *IN, 'Handle';
print {*IN} {};
#~ $got  Int | HashRef
my $line = <IN>;
#~ $line  Str | Undef | ArrayRef
