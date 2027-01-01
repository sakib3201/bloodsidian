# Packs what tools/package.sh built: rpmbuild -bb --define "version_ X" --define "tree_ FOLDER" packaging/bloodsidian.spec
%global debug_package %{nil}
%global __brp_strip %{nil}
# Its own graphics library is not offered to other packages, and not asked of them.
%global __provides_exclude_from ^%{_prefix}/lib/bloodsidian/.*$
%global __requires_exclude ^libwgpu_native.*$
%global id io.github.sakib3201.Bloodsidian
Name: bloodsidian
Version: %{version_}
Release: 1%{?dist}
Summary: A light app for a folder of Markdown notes
License: MIT AND OFL-1.1 AND (MIT OR Apache-2.0)
URL: https://bloodsidian.pages.dev/
ExclusiveArch: x86_64
Recommends: wl-clipboard
Recommends: hunspell
Recommends: poppler-utils
Recommends: google-noto-sans-vf-fonts
Recommends: git-core

%description
Bloodsidian opens a folder of plain Markdown files, such as an Obsidian vault, and shows, searches and edits them.

%install
mkdir -p %{buildroot}%{_prefix}/lib %{buildroot}%{_bindir}
cp -r %{tree_}/lib/bloodsidian %{buildroot}%{_prefix}/lib/
# dnf brings the updates.
rm %{buildroot}%{_prefix}/lib/bloodsidian/bin/bloodsidian-update
cp -r %{tree_}/share %{buildroot}%{_datadir}
for n in bloodsidian bloodsidian-mcp; do ln -s ../lib/bloodsidian/bin/$n %{buildroot}%{_bindir}/$n; done

%files
%dir %{_prefix}/lib/bloodsidian
%license %{_prefix}/lib/bloodsidian/LICENSES
%{_prefix}/lib/bloodsidian/bin
%{_prefix}/lib/bloodsidian/lib
%{_prefix}/lib/bloodsidian/assets
%{_bindir}/bloodsidian
%{_bindir}/bloodsidian-mcp
%{_datadir}/applications/%{id}.desktop
%{_datadir}/metainfo/%{id}.metainfo.xml
%{_datadir}/krunner/dbusplugins/%{id}.desktop
%{_datadir}/dbus-1/services/%{id}.Search.service
%{_datadir}/icons/hicolor/scalable/apps/%{id}.svg
