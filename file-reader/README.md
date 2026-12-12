# File Reader - East SMP

A standalone file reader application that can read and display HTML and PDF files from the East-SMP project directory.

## Features

- Read and display HTML files from the East-SMP project (index.html, story.html, etc.)
- View PDF documents including ESS-rules.pdf
- Local-first operation with no cloud dependencies
- Clean, consistent design matching East SMP aesthetics
- Responsive design that works on all devices

## Usage

1. Open `index.html` in a web browser
2. Select an HTML file from the dropdown menu
3. Click "View File" to display the content
4. For PDF files, select a PDF and click "View PDF"

## Files Included

- `index.html` - Main application page
- `style.css` - Styling for the application
- `script.js` - JavaScript functionality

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

## Development

To extend this application:
1. Add more file types to the dropdown menus
2. Implement more sophisticated HTML parsing and display
3. Add PDF.js integration for full PDF functionality
4. Include additional styling options
5. Add file upload capabilities for custom files

## License

This project is part of the East SMP ecosystem and follows the same licensing as the main project.