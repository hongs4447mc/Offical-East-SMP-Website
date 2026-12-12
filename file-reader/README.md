# East SMP File Reader

A standalone application to read and display HTML and PDF files from the East-SMP project directory.

## Features

- Read and display HTML files from the East-SMP project (index.html, story.html, etc.)
- View PDF documents including ESS-rules.pdf
- Local-first operation with no cloud dependencies
- Clean, consistent design matching East SMP aesthetics
- Responsive design that works on all devices

## Usage

1. Select an HTML file from the dropdown menu
2. Click "View File" to display the content
3. For PDF files, select a PDF and click "View PDF"

## Design System

This application follows the East SMP design system with:
- Dark theme with blue accents (#00cfff)
- Glassmorphism effects
- Responsive layout
- Smooth animations and transitions
- Clean typography using Inter font

## Local Operation

The application operates completely locally without any cloud dependencies:
- All files are loaded from the local filesystem
- No external API calls or network requests
- No cookies or tracking
- Full data sovereignty

## Browser Compatibility

The application works in modern browsers that support:
- Fetch API
- FileReader API
- Modern CSS features (flexbox, grid, custom properties)
- Embedded PDF display

## Limitations

- HTML content is displayed as-is with basic styling
- PDF viewing relies on browser embedding capabilities
- No advanced PDF features (annotations, search, etc.)
- File paths are relative to the application directory

## File Structure

```
file-reader/
├── index.html          # Main application page
├── style.css           # Application styles
├── script.js           # Application logic
└── README.md           # This file
```

## Development Notes

This is a standalone application that can be run directly from the file system. It uses relative paths to access files in the parent East-SMP project structure.

To run:
1. Open `index.html` in a web browser
2. Select files from the dropdown menus
3. Click "View File" or "View PDF" to display content

The application assumes it's running from within the `file-reader/` directory and accesses parent directories for files.