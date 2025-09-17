#!/bin/bash
#
###############################################################################################################################################
#
# ABOUT THIS PROGRAM
#
#	TagTeamTime.sh
#	https://github.com/Headbolt/TagTeamTime
#
#   This Script is designed for use in JAMF
#
#   - This script will ...
#			Detect if the Check and Update the Asset Tag Value on a Computer Record with specific words
#			This enables the Asset Tag to be used with Smart Groups as a Multi Variable
#
#			The Following Variables should be defined
#			Variable 4 - Named "DesiredValue - eg. GrayscaleWallpaper"
#			Variable 5 - Named "API URL - eg. https://mycompany.jamfcloud.com"
#			Variable 6 - Named "API User - eg. API-User"
#			Variable 7 - Named "API User Password - eg. YetAnotherPasswordyThing"
#
#			The API User set in Variable 5 will need the following permisions ONLY
#			Jamf Pro Server Objects > Read perms for Computers
#
###############################################################################################################################################
#
# HISTORY
#
#	Version: 1.0 - 17/09/2025
#
#	- 17/09/2025 - V1.0 - Created by Headbolt
#

###############################################################################################################################################
#
# DEFINE VARIABLES & READ IN PARAMETERS
#
###############################################################################################################################################
#
ScriptVer=v1.0
DesiredValue=${4} # Grab the Desired Value from JAMF variable #4 eg. GrayscaleWallpaper"
apiURL=${5} # Grab the username for API Login from JAMF variable #5 eg. username
apiUser=${6} # Grab the password for API Login from JAMF variable #6 eg. password
apiPass=${7} # Grab the username for FileVault unlock from JAMF variable #7 eg. username
#
LoopCounter=0 # Set the Loop Counter for Multiple Checks to an Initial 0
udid=$(/usr/sbin/system_profiler SPHardwareDataType | /usr/bin/awk '/Hardware UUID:/ { print $3 }') # Grab UUID of machine
#
ScriptName="MacOS | AssetTag Update Multi Value" # Set the name of the script for later logging
ExitCode=0 # Set Initial ExitCode
#
###############################################################################################################################################
#
# SCRIPT CONTENTS - DO NOT MODIFY BELOW THIS LINE
#
###############################################################################################################################################
#
# Defining Functions
#
###############################################################################################################################################
#
# Verifiy all Required Parameters are set.
#
ParameterCheck(){
#
/bin/echo 'Checking parameters.'
#
# Verify all parameters are present
#
if [ "$DesiredValue" == "" ]
	then
	    /bin/echo "Error:  The parameter 'Desired Value' is blank.  Please specify."
		ExitCode=1
		ScriptEnd
fi
#
if [ "$apiURL" == "" ]
	then
	    /bin/echo "Error:  The parameter 'API URL' is blank.  Please specify a URL."
		ExitCode=1
		ScriptEnd
fi
#
if [ "$apiUser" == "" ]
	then
	    /bin/echo "Error:  The parameter 'API Username' is blank.  Please specify a user."
		ExitCode=1
		ScriptEnd
fi
#
if [ "$apiPass" == "" ]
	then
	    /bin/echo "Error:  The parameter 'API Password' is blank.  Please specify a password."
		ExitCode=1
		ScriptEnd
fi
#
/bin/echo 'Parameters Verified.'
#
}
#
###############################################################################################################################################
#
# Auth Token Function
#
AuthToken (){
#
/bin/echo 'Getting Athentication Token from JAMF'
rawtoken=$(curl -s -u "${apiUser}:${apiPass}" -X POST "${apiURL}/api/v1/auth/token" | grep token) # This Authenticates against the JAMF API with the Provided details and obtains an Authentication Token
rawtoken=${rawtoken%?};
token=$(echo $rawtoken | awk '{print$3}' | cut -d \" -f2)
#
}
#
###############################################################################################################################################
#
# Get Asset Tag Function
#
GetAssetTagValue (){
#
/bin/echo 'Grabbing Current Value Of Asset Tag From JAMF API'
AssetTag=$(curl -s -X GET "${apiURL}/JSSResource/computers/udid/$udid/subset/general" -H 'Authorization: Bearer '$token'' | xpath -e "//asset_tag" 2>&1 | awk '/asset_tag/' | cut -c 12- | rev | cut -c 13- | rev )
/bin/echo # Outputting a Blank Line for Reporting Purposes
/bin/echo 'Current Value Of Asset Tag is "'$AssetTag'"'
#
}
#
###############################################################################################################################################
#
# Get Asset Tag Function
#
CheckAssetTagValue (){
#
/bin/echo 'Desired Value to be in Asset Tag is "'$DesiredValue'"'
#
AssetTagCheck=$( /bin/echo "$AssetTag" | grep "$DesiredValue" )
/bin/echo # Outputting a Blank Line for Reporting Purposes
#
if [ "$AssetTagCheck" == "" ]
	then
		/bin/echo 'The Desired Value DOES NOT appear to be in the Asset Tag value'
		LoopCounter=$((LoopCounter+1))
		#
		if [[ "$LoopCounter" -le "1" ]]
			then
				SectionEnd
				InsertAssetTagValue
		fi    
	else
		/bin/echo 'The Desired Value appears be in the Asset Tag value'
fi
#
}
#
###############################################################################################################################################
#
# Insert Asset Tag Function
#
InsertAssetTagValue (){
#
/bin/echo 'Current Value Of Asset Tag is "'$AssetTag'"'
/bin/echo # Outputting a Blank Line for Reporting Purposes
NewAssetTag=$(/bin/echo "$AssetTag" "$DesiredValue")
/bin/echo 'New Value Of Asset Tag will be "'$NewAssetTag'"'
/bin/echo # Outputting a Blank Line for Reporting Purposes
/bin/echo 'Running Command "'/usr/local/bin/jamf recon -skipApps -skipFonts -skipPlugins -assetTag "${NewAssetTag}"'"' # Outputting a Blank Line for Reporting Purposes
/bin/echo # Outputting a Blank Line for Reporting Purposes
/usr/local/bin/jamf recon -skipApps -skipFonts -skipPlugins -assetTag "${NewAssetTag}"
#
SectionEnd
/bin/echo 'Re-Checking Value'
#
SectionEnd
GetAssetTagValue
#
SectionEnd
CheckAssetTagValue
#
}
#
###############################################################################################################################################
#
# Script Start Function
#
ScriptStart(){
#
/bin/echo # Outputting a Blank Line for Reporting Purposes
SectionEnd
/bin/echo Starting Script '"'$ScriptName'"'
/bin/echo Script Version '"'$ScriptVer'"'
/bin/echo # Outputting a Blank Line for Reporting Purposes
/bin/echo  ----------------------------------------------- # Outputting a Dotted Line for Reporting Purposes
/bin/echo # Outputting a Blank Line for Reporting Purposes
#
}
#
###############################################################################################################################################
#
# Section End Function
#
SectionEnd(){
#
/bin/echo # Outputting a Blank Line for Reporting Purposes
/bin/echo  ----------------------------------------------- # Outputting a Dotted Line for Reporting Purposes
/bin/echo # Outputting a Blank Line for Reporting Purposes
#
}
#
###############################################################################################################################################
#
# Script End Function
#
ScriptEnd(){
#
/bin/echo Ending Script '"'$ScriptName'"'
/bin/echo # Outputting a Blank Line for Reporting Purposes
/bin/echo  ----------------------------------------------- # Outputting a Dotted Line for Reporting Purposes
/bin/echo # Outputting a Blank Line for Reporting Purposes
exit $ExitCode
#
}
#
###############################################################################################################################################
#
# End Of Function Definition
#
###############################################################################################################################################
#
# Beginning Processing
#
###############################################################################################################################################
#
ScriptStart
SectionEnd
#
ParameterCheck
SectionEnd
#
AuthToken
SectionEnd
#
GetAssetTagValue
SectionEnd
#
CheckAssetTagValue
SectionEnd
ScriptEnd
