document.addEventListener("DOMContentLoaded", function () {

    const savedTheme = localStorage.getItem("theme");

    if (savedTheme === "dark") {
        document.body.classList.add("dark");

        const darkToggle = document.getElementById("darkModeToggle");
        if (darkToggle) {
            darkToggle.checked = true;
        }
    }

    document.querySelectorAll(".menu button").forEach(function (button) {
        button.addEventListener("click", function () {
            const menu = this.closest(".menu");
            menu.classList.toggle("open");
        });
    });

    const darkToggle = document.getElementById("darkModeToggle");

    if (darkToggle) {
        darkToggle.addEventListener("change", function () {

            if (this.checked) {
                document.body.classList.add("dark");
                localStorage.setItem("theme", "dark");
            } else {
                document.body.classList.remove("dark");
                localStorage.setItem("theme", "light");
            }

        });
    }

    setTimeout(function () {
        document.querySelectorAll(".alert").forEach(function (alert) {
            alert.style.display = "none";
        });
    }, 3000);

});

function toggleProfile() {
    const menu = document.getElementById("profileMenu");
    if (menu) {
        menu.classList.toggle("show");
    }
}

function toggleDark() {
    document.body.classList.toggle("dark");

    if (document.body.classList.contains("dark")) {
        localStorage.setItem("theme", "dark");
    } else {
        localStorage.setItem("theme", "light");
    }
}