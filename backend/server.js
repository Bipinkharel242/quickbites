import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import multer from "multer";

dotenv.config();

const app = express();
const upload = multer({ storage: multer.memoryStorage() });

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
  res.send("QuickBites AI backend running");
});

app.post("/analyze-food", upload.single("image"), async (req, res) => {
  try {
    const aiResults = [
      `
🍛 Detected Food: Rice Bowl

Estimated Calories: 520 kcal
Protein: Medium
Carbohydrates: High
Fat: Low to Moderate
Hydration Score: Good

Health Tip:
Add more vegetables and lean protein for better balance.
      `,
      `
🍔 Detected Food: Burger Meal

Estimated Calories: 780 kcal
Protein: High
Carbohydrates: Medium
Fat: High

Health Tip:
Try grilled chicken instead of fried for a healthier option.
      `,
      `
🥗 Detected Food: Healthy Salad Bowl

Estimated Calories: 340 kcal
Protein: Medium
Carbohydrates: Low
Fat: Healthy fats detected

Health Tip:
Excellent healthy choice with balanced nutrients.
      `,
      `
🍕 Detected Food: Pizza

Estimated Calories: 850 kcal
Protein: Medium
Carbohydrates: High
Fat: High

Health Tip:
Limit portion size and drink more water today.
      `,
    ];

    const randomResult =
        aiResults[Math.floor(Math.random() * aiResults.length)];

    res.json({
      result: randomResult,
    });
  } catch (error) {
    res.status(500).json({
      error: "AI simulation failed",
    });
  }
});

const PORT = process.env.PORT || 5001;

app.listen(PORT, () => {
  console.log(`QuickBites AI backend running on http://localhost:${PORT}`);
});