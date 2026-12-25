#pragma once

#include <qstring.h>

#include "settings/objectnode.hpp"
#include "common.hpp"

namespace caelestia::shell::config {

using Qt::StringLiterals::operator""_s;

class SoundsConfig : public settings::ObjectNode {
    CONFIG_NODE(SoundsConfig, settings::ObjectNode)

    CONFIG_GLOBAL_PROPERTY(bool, enabled, true)
    CONFIG_GLOBAL_PROPERTY(QString, theme, u"ocean"_s)
    CONFIG_GLOBAL_PROPERTY(qreal, volume, 0.7)
    CONFIG_GLOBAL_PROPERTY(bool, notifications, true)
    CONFIG_GLOBAL_PROPERTY(bool, transientNotifications, false)
    CONFIG_GLOBAL_PROPERTY(bool, volumeChange, true)
    CONFIG_GLOBAL_PROPERTY(bool, power, true)
    CONFIG_GLOBAL_PROPERTY(bool, devices, true)
    CONFIG_GLOBAL_PROPERTY(bool, session, true)
    CONFIG_GLOBAL_PROPERTY(bool, screenshot, true)
};

} // namespace caelestia::shell::config
