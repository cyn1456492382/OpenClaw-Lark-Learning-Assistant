#!/usr/bin/env python3
import pptx
import sys
import os
from pathlib import Path

def extract_pptx_content(file_path):
    """Extract text content from PPTX file"""
    try:
        # Load the presentation
        prs = pptx.Presentation(file_path)
        
        # Extract text from each slide
        slides_content = []
        for i, slide in enumerate(prs.slides):
            slide_content = []
            for shape in slide.shapes:
                if hasattr(shape, "text"):
                    text = shape.text.strip()
                    if text:
                        slide_content.append(text)
            
            slides_content.append({
                'slide_number': i + 1,
                'content': '\n'.join(slide_content)
            })
        
        return slides_content
    except Exception as e:
        print(f"Error processing PPTX file: {str(e)}")
        return None

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 extract_pptx_content.py <pptx_file_path>")
        sys.exit(1)
    
    file_path = sys.argv[1]
    
    if not os.path.exists(file_path):
        print(f"File not found: {file_path}")
        sys.exit(1)
    
    content = extract_pptx_content(file_path)
    
    if content:
        # Print the structure
        print("=== PPTX Content Structure ===")
        for slide in content:
            print(f"\nSlide {slide['slide_number']}:")
            print("-" * 40)
            print(slide['content'])
    else:
        print("Failed to extract content from PPTX file")
        sys.exit(1)