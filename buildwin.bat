@echo off
"C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe" VSFilterMod.sln /p:Configuration="Release (MOD)" /p:Platform=x64 /m /v:m /t:Rebuild
