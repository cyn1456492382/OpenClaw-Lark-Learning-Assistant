import pptx
import sys
import os

def extract_ppt_content(pptx_path):
    """Extract text content from PowerPoint presentation"""
    try:
        # Load the presentation
        prs = pptx.Presentation(pptx_path)
        
        # Initialize content list
        content = []
        
        # Iterate through slides
        for i, slide in enumerate(prs.slides):
            slide_content = f"=== Slide {i+1} ===\n"
            
            # Extract text from shapes
            for shape in slide.shapes:
                if hasattr(shape, "text"):
                    text = shape.text.strip()
                    if text:
                        slide_content += text + "\n"
            
            # Add slide content to list
            if slide_content.strip() != f"=== Slide {i+1} ===":
                content.append(slide_content)
        
        return "\n".join(content)
    
    except Exception as e:
        return f"Error extracting content: {str(e)}"

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python extract_ppt_content.py <pptx_file_path>")
        sys.exit(1)
    
    pptx_path = sys.argv[1]
    if not os.path.exists(pptx_path):
        print(f"Error: File {pptx_path} not found")
        sys.exit(1)
    
    content = extract_ppt_content(pptx_path)
    print(content)