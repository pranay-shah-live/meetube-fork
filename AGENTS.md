## Push updates workflow
1. Check the branch you are working on.
2. Commit changes there. Check for conflicts. If conflicts found, do not merge. Report back to user.
3. If no conflicts found, commit, then push.
4. Trigger new build. Unless asked not to.
5. Follow build instructions specific to the repo.
6. Start a listener to monitor build. If build fails, investigate and fix. Unless fix involves rolling back any features added during commit. In which case, report back to the user.
7. If fix involves minor compilation errors, fix and start building again. Repeat from Step 5.
8. Once build is successful, push it to release.
9. Report back to user once release is pushed.
