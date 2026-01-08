# SCUT Lab Report Templates (Sophomore Year, Spring Semester)

A collection of LaTeX templates for lab reports from South China University of Technology (SCUT), covering courses in the second semester of sophomore year.

> **Disclaimer**: These templates are provided for **reference and learning purposes only**. Directly copying others' work constitutes academic misconduct. Please use these templates to save time on formatting while writing your own original content.

## Courses Included

| Folder | Course | Language |
|--------|--------|----------|
| `Computer_Network/` | Computer Networks | English |
| `Computer_Organization/` | Computer Organization & Architecture | Chinese |
| `Digital_Logic/` | Digital Logic Circuits | Chinese |
| `DSP/` | Digital Signal Processing (3 labs) | Chinese |

## Quick Start

1. **Choose a template** - Navigate to the course folder you need
2. **Read the README** - Each folder contains a Chinese README with detailed instructions
3. **Modify personal info** - Replace name, student ID, class, date, etc.
4. **Replace content** - Add your own experiment screenshots and descriptions
5. **Compile with XeLaTeX** - Use [Overleaf](https://www.overleaf.com) (recommended) or local TeX distribution

## Compilation

These templates require **XeLaTeX** compiler due to Chinese font support.

### Using Overleaf (Recommended)
1. Zip the desired course folder
2. Upload to Overleaf as a new project
3. Set compiler to **XeLaTeX** in Menu → Compiler
4. Click Recompile

### Local Compilation
```bash
# Requires TeX Live (Full) or MiKTeX
cd <course_folder>
xelatex main.tex
xelatex main.tex  # Run twice for correct TOC
```

## Project Structure

```
.
├── Computer_Network/
│   ├── README.md          # Usage instructions (Chinese)
│   └── CN/
│       ├── main.tex       # Main LaTeX file
│       ├── Task1-4/       # Experiment screenshots
│       └── ...
│
├── Computer_Organization/
│   ├── README.md
│   ├── main.tex
│   ├── 实验2-4/           # Lab 2-4 screenshots
│   └── ...
│
├── Digital_Logic/
│   ├── README.md
│   └── DE/
│       ├── main.tex
│       └── ...
│
└── DSP/
    ├── README.md
    ├── DSP_Lab_1/         # Signal Generation & Time-domain Processing
    ├── DSP_Lab_2/         # DFT/FFT Properties & Applications
    └── DSP_Lab_3/         # FIR & IIR Filter Design
```

## Requirements

- XeLaTeX compiler
- CTeX package (for Chinese support)
- Fonts included in each template folder (`.ttf` files)

## Author

**Haoyu Gu (顾昊瑜)**
School of Future Technology, SCUT
GitHub: [@Haoyu-Gu](https://github.com/Haoyu-Gu)

## Support

If you find this project helpful, please consider:
- ⭐ **Starring** this repository
- 🔔 **Following** me on GitHub
- 📢 **Sharing** with your classmates

## License

This project is for educational purposes. Feel free to use and modify these templates for your own lab reports.

## Contributing

If you find any issues or have improvements, feel free to open an issue or submit a pull request.

---

*Created for SCUT students. Good luck with your labs!*
