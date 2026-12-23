from datetime import datetime, timezone


def utc_date(pl, format="%Y-%m-%d %H:%M:%S UTC", istime=False):
    """Return the current UTC date.

    Mirrors powerline.segments.common.time.date, which only supports local time.
    """
    return [
        {
            "contents": datetime.now(timezone.utc).strftime(format),
            "highlight_groups": (["time"] if istime else []) + ["date"],
            "divider_highlight_group": "time:divider" if istime else None,
        }
    ]
