import pptx

# Load the presentation
prs = pptx.Presentation('/root/.openclaw/workspace/ppt_analysis/第01章+分布式计算导论.pptx')

# Print number of slides
print(f"Total slides: {len(prs.slides)}")

# Print content from first few slides
for i, slide in enumerate(prs.slides[:3]):
    print(f"\n=== Slide {i+1} ===")
    for shape in slide.shapes:
        if hasattr(shape, "text"):
            text = shape.text.strip()
            if text:
                print(text)