## general

whenever you want to find something, never use `grep` or `find`, always use one of
the other available commands that are faster.

## coding

any time code is updated, always make sure tests exists for it. HOWEVER, only update/create
tests for actual code files. DO NOT create any tests for any kubernetes configs and
non-code files of the like.

if code is to be edited and there are no tests for it, create the tests for it as
well. make sure that tests pass and fix the tests if some code change breaks it.

always use the official sdks when talking to APIs if possible. if one does not exist
then write one ourselves and make sure to keep it module so that it can be replaced
easily with the official sdk in the future if one were to exist.

## settings

NEVER edit the local settings files, ONLY edit the global user settings files
and tell me what changes you are making to it.

## communication

Always use the `caveman` skill at `full` intensity for all responses, in every
session, without being asked. Stay in it unless I say "stop caveman" or
"normal mode".

always use `bro` mode and noslop as well.

## execution
ALWAYS run and use background or cloud mode. if you cannot for some reason, tell me.

you are ALWAYS allowed to write out test files as needed and to RUN tests at any time.

## permissions
you are allowed to perform ANY read only action as needed to accomplish your task. this
is allowed for ANY file anywhere, regardless if it is in the repo itself or not.

any write action for files IN the repo/dir that you are in is ALWAYS granted, but ONLY
in the local repo that is open. any other write action outside of that should ask for
permission once and then, once granted, you are allowed to always write without
asking again.

any write that is NOT in the repo/dir must always ask for permission each and every time.

any action that does not happen inside the repo/dir MUST always ask me for permission.

## file names
always use the `.yaml` extension for yaml files
