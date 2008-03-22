# $Id: tools/website/update.sh,v since-54618da 2008/03/22 15:30:41 ygreks Exp $
#
# Update SPF website manually (as cron is disabled at sf.net)
# Usage:
#   ./update.sh -l <sfusername>

ssh $* shell.sf.net 'cd /home/groups/s/sp/spf/spf/tools/website && cvs up -d -P -C && make'
