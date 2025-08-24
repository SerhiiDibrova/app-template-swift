package com.company.formsetting.networking;

import java.net.InetAddress;
import java.net.Inet4Address;
import java.net.Inet6Address;
import java.net.NetworkInterface;
import java.net.SocketException;
import java.util.Enumeration;

public final class InternetReachability {
    private InternetReachability() {}

    public static boolean isNetworkAvailable() {
        try {
            Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
            if (interfaces == null) {
                return false;
            }
            while (interfaces.hasMoreElements()) {
                NetworkInterface nif = interfaces.nextElement();
                if (nif == null) continue;
                try {
                    if (!nif.isUp()) continue;
                } catch (SocketException e) {
                    continue;
                }
                if (nif.isLoopback() || nif.isVirtual()) continue;

                Enumeration<InetAddress> addrs = nif.getInetAddresses();
                while (addrs.hasMoreElements()) {
                    InetAddress addr = addrs.nextElement();
                    if (addr == null) continue;
                    if (!addr.isAnyLocalAddress() && !addr.isLoopbackAddress()) {
                        return true;
                    }
                    if (addr instanceof Inet4Address || addr instanceof Inet6Address) {
                        if (!addr.isLoopbackAddress()) {
                            return true;
                        }
                    }
                }
            }
        } catch (SocketException ignored) {
        }
        return false;
    }
}