#!/bin/bash
i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).num'
i3-msg -t subscribe -m '["workspace"]' | while read -r _; do
    i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).num'
done
