import QtQuick
import Quickshell.Io
import qs.Commons

Item {
    id: root

    // Plugin API (injected by PluginService)
    property var pluginApi: null

    property variant gpus: []
    property alias setPowerLimit: setPowerLimit

    Component.onCompleted: {
        Logger.i("Nvidia Power", "Plugin started.");
        // getGPUs.run();
    }

    Timer {
        id: timer
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: getGPUs.run();
    }

    Item {
        id: getGPUs
        function run() {
            requestNvidiaSmi.running = true;
        }
        property Process requestNvidiaSmi: Process {
            running: false
            // nvidia-smi --query-gpu index,name,driver_version,power.min_limit,power.max_limit,power.limit --format csv,noheader,nounits
            command: ["nvidia-smi", "--query-gpu", "index,name,driver_version,power.draw,power.min_limit,power.max_limit,power.limit,utilization.gpu,memory.used,memory.total,temperature.gpu", "--format", "csv,noheader,nounits"]
            stdout: StdioCollector {
                id: stdoutCollector
                onDataChanged: {
                    const gpus = stdoutCollector.text.trim().split("\n").reduce((acc, line) => {
                        const l = line.split(", ");
                        const index = parseInt(l.shift());
                        const name = l.shift();
                        const driverVersion = l.shift();
                        const powerDraw = parseInt(l.shift());
                        const powerLimitMin = parseInt(l.shift());
                        const powerLimitMax = parseInt(l.shift());
                        const powerLimitCurrent = parseInt(l.shift());
                        const gpuUtilization = parseInt(l.shift());
                        const memoryUsed = parseInt(l.shift());
                        const memoryTotal = parseInt(l.shift());
                        const gpuTemperature = parseInt(l.shift());
                        return [...acc,
                            {
                                index,
                                name,
                                driverVersion,
                                powerDraw,
                                powerLimitMin,
                                powerLimitMax,
                                powerLimitCurrent,
                                gpuUtilization,
                                memoryUsed,
                                memoryTotal,
                                gpuTemperature
                            }
                        ];
                    }, []);
                    Logger.i("Nvidia Power", JSON.stringify(gpus));
                    Logger.i("Nvidia Power", `Found ${gpus.length} GPU: ${gpus.map(gpu => `[${gpu.index}] ${gpu.name}`).join()}`);
                    root.gpus = gpus;
                }
            }
            stderr: StdioCollector {
                id: stderrCollector
                onDataChanged: {
                    if (!stderrCollector.text)
                        return;
                    Logger.e("Nvidia Power", `Error: ${stderrCollector.text}`);
                }
            }
        }
    }

    Item {
        id: setPowerLimit
        property int gpuId: 0
        property int powerLimit: 0
        function run(gpuId: int, powerLimit: int) {
            setPowerLimit.gpuId = gpuId;
            setPowerLimit.powerLimit = powerLimit;
            requestNvidiaSmi.running = true;
        }
        property Process requestNvidiaSmi: Process {
            running: false
            // command: ["pkexec", "nvidia-smi", "--id", setPowerLimit.gpuId, "--power-limit", setPowerLimit.powerLimit]
            command: ["sudo", "nvidia-smi", "--id", setPowerLimit.gpuId, "--power-limit", setPowerLimit.powerLimit]
            stdout: StdioCollector {
                onDataChanged: {
                    getGPUs.run();
                }
            }
            stderr: StdioCollector {
                onDataChanged: {
                    if (!stderrCollector.text)
                        return;
                    Logger.e("Nvidia Power", `Error: ${stderrCollector.text}`);
                }
            }
        }
    }
}
