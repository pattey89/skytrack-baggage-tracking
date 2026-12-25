document.addEventListener("DOMContentLoaded", () => {
    const $ = (id) => document.getElementById(id);

    // ==========================================
    // DASHBOARD NAVIGATION
    // ==========================================

    const tabs = document.querySelectorAll(".tab");
    const panels = document.querySelectorAll(".panel");

    tabs.forEach((tab) => {
        tab.addEventListener("click", () => {
            tabs.forEach((item) => {
                item.classList.remove("active");
            });

            panels.forEach((panel) => {
                panel.hidden = true;
            });

            tab.classList.add("active");

            const targetPanel = document.getElementById(
                tab.dataset.panel
            );

            if (targetPanel) {
                targetPanel.hidden = false;
            }
        });
    });


    // ==========================================
    // API REQUEST HANDLER
    // ==========================================

    async function apiRequest(url, options = {}) {
        const response = await fetch(url, options);
        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.error || "Request failed");
        }

        return data;
    }


    // ==========================================
    // CHECK API HEALTH
    // ==========================================

    async function checkHealth() {
        try {
            await apiRequest("/health");

            $("system-health").textContent = "Operational";
            $("health-indicator").style.backgroundColor = "#22c55e";

        } catch (error) {
            $("system-health").textContent = "Unavailable";
            $("health-indicator").style.backgroundColor = "#ef4444";
        }
    }


    // ==========================================
    // TRACK BAGGAGE
    // ==========================================

    $("tracking-form").addEventListener("submit", async (event) => {
        event.preventDefault();

        const bagTag = $("tracking-tag").value.trim().toUpperCase();

        try {
            const bag = await apiRequest(
                `/bags/${encodeURIComponent(bagTag)}`
            );

            $("result-tag").textContent = bag.bag_tag;

            $("result-status").textContent =
                bag.current_status || bag.status;

            $("result-origin").textContent = bag.origin;
            $("result-flight").textContent = bag.flight;
            $("result-destination").textContent = bag.destination;

            const history = $("tracking-history");
            history.replaceChildren();

            (bag.history || []).forEach((entry) => {
                const item = document.createElement("div");
                item.className = "history-item";

                const status = document.createElement("strong");
                status.textContent = entry.status;

                const timestamp = document.createElement("p");

                timestamp.textContent = new Date(
                    entry.timestamp
                ).toLocaleString();

                item.append(status, timestamp);
                history.appendChild(item);
            });

            $("tracking-result").hidden = false;
            $("tracking-result").style.display = "block";

        } catch (error) {
            $("tracking-result").style.display = "none";
            alert(error.message);
        }
    });


    // ==========================================
    // REGISTER BAGGAGE
    // ==========================================

    $("registration-form").addEventListener("submit", async (event) => {
        event.preventDefault();

        const bag = {
            bag_tag: $("register-tag").value.trim().toUpperCase(),
            flight: $("register-flight").value.trim().toUpperCase(),
            origin: $("register-origin").value.trim().toUpperCase(),
            destination: $("register-destination").value.trim().toUpperCase()
        };

        try {
            const data = await apiRequest("/bags", {
                method: "POST",

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(bag)
            });

            alert(data.message || "Bag registered successfully");

            event.target.reset();

            await loadBags();

        } catch (error) {
            alert(error.message);
        }
    });


    // ==========================================
    // UPDATE BAGGAGE STATUS
    // ==========================================

    $("update-form").addEventListener("submit", async (event) => {
        event.preventDefault();

        const bagTag = $("update-tag").value.trim().toUpperCase();

        const status = $("update-status").value;

        try {
            const data = await apiRequest(
                `/bags/${encodeURIComponent(bagTag)}/status`,
                {
                    method: "PUT",

                    headers: {
                        "Content-Type": "application/json"
                    },

                    body: JSON.stringify({ status })
                }
            );

            alert(data.message || "Status updated successfully");

            event.target.reset();

            await loadBags();

        } catch (error) {
            alert(error.message);
        }
    });


    // ==========================================
    // LOAD BAGGAGE RECORDS AND METRICS
    // ==========================================

    async function loadBags() {
        try {
            const data = await apiRequest("/bags");

            const bags = data.bags || [];

            const table = $("baggage-table-body");

            table.replaceChildren();

            bags.forEach((bag) => {
                const row = document.createElement("tr");

                const values = [
                    bag.bag_tag,
                    bag.flight,
                    bag.origin,
                    bag.destination,
                    bag.status || bag.current_status
                ];

                values.forEach((value) => {
                    const cell = document.createElement("td");

                    cell.textContent = value || "—";

                    row.appendChild(cell);
                });

                table.appendChild(row);
            });

            const countStatus = (status) =>
                bags.filter(
                    (bag) =>
                        (bag.status || bag.current_status) === status
                ).length;

            $("metric-total").textContent =
                data.total_bags ?? bags.length;

            $("metric-checked-in").textContent =
                countStatus("Checked In");

            $("metric-in-transit").textContent =
                countStatus("In Transit");

            $("metric-delivered").textContent =
                countStatus("Delivered");

        } catch (error) {
            console.error("Failed to load baggage:", error);
        }
    }


    // ==========================================
    // MANUAL REFRESH
    // ==========================================

    $("refresh-bags").addEventListener("click", loadBags);


    // ==========================================
    // INITIALIZE DASHBOARD
    // ==========================================

    checkHealth();
    loadBags();


    // ==========================================
    // AUTOMATIC REFRESH EVERY 30 SECONDS
    // ==========================================

    setInterval(() => {
        checkHealth();
        loadBags();
    }, 30000);

});