# East SMP File Reader

A file reader application that can read and display various file types within the East SMP project, including:

- HTML pages from the East-SMP project (index.html, story.html, etc.)
- CSS stylesheets (styles.css, navbar.css, etc.)
- JavaScript files (main.js, etc.)
- Markdown documentation (README.md)
- Plain text files

## Features

- Supports reading multiple file types with appropriate display formatting
- Responsive design that works on all device sizes
- Integration with the existing East SMP design system
- Easy navigation between different project files
- Error handling for missing or inaccessible files

## Usage

1. Select a file from the dropdown menu
2. Click "Load File" to view its contents
3. The application will automatically detect the file type and display it appropriately:
   - HTML files open in an iframe
   - CSS and JS files display as formatted text
   - Markdown files convert to HTML
   - Other text files display as plain text

## File Types Supported

- `.html`, `.htm` - HTML content in iframe
- `.css` - CSS styles with syntax highlighting
- `.js` - JavaScript code with syntax highlighting
- `.md` - Markdown documentation
- All other file types - Plain text display

## Design Integration

This file reader maintains the East SMP design system:
- Uses the same color palette (electric blue, accent cyan)
- Inherits typography from the main project
- Follows the same styling patterns and components
- Responsive layout that adapts to different screen sizes