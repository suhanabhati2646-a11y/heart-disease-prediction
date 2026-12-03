
const form = document.getElementById("predictionForm");
const resultBox = document.getElementById("result");
const predictButton = form.querySelector("button[type='submit']");

form.addEventListener("submit", async function(event) {
    event.preventDefault();

    const fields = [
        "Age",
        "Sex",
        "ChestPainType",
        "RestingBP",
        "Cholesterol",
        "FastingBS",
        "RestingECG",
        "MaxHR",
        "ExerciseAngina",
        "Oldpeak",
        "ST_Slope"
    ];

    const numericFields = [
        "Age",
        "RestingBP",
        "Cholesterol",
        "FastingBS",
        "MaxHR",
        "Oldpeak"
    ];

    const data = {};

    for (const field of fields) {
        const value = document.getElementById(field).value;

        if (value.trim() === "") {
            alert("Please complete all fields.");
            return;
        }

        data[field] = numericFields.includes(field)
            ? Number(value)
            : value;
    }

    resultBox.classList.add("show");
    resultBox.textContent =
        "Connecting to your trained Logistic Regression model...";

    predictButton.disabled = true;

    try {
        const response = await fetch(
            "http://127.0.0.1:8000/predict",
            {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify(data)
            }
        );

        const answer = await response.json();

        if (!response.ok) {
            throw new Error(
                answer.error || "The prediction request failed."
            );
        }

        const heading = answer.prediction === "1"
            ? "Heart Disease (Class 1)"
            : "No Heart Disease (Class 0)";

        resultBox.replaceChildren();

        const title = document.createElement("h3");
        title.textContent = "Prediction Result";

        const result = document.createElement("p");
        result.textContent = heading;

        const model = document.createElement("p");
        model.textContent = "Model: Logistic Regression";

        const note = document.createElement("p");
        note.textContent =
            "Educational demonstration only. This is not a medical diagnosis.";

        resultBox.append(title, result, model, note);

    } catch (error) {
        resultBox.textContent =
            "Unable to make prediction: " + error.message;

    } finally {
        predictButton.disabled = false;
    }
});
