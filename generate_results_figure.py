import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import Rectangle
import matplotlib.patches as mpatches

# Set style
plt.style.use('seaborn-v0_8-darkgrid')
fig = plt.figure(figsize=(16, 10))
fig.suptitle('Smart To-Do: Performance Metrics and Results', fontsize=20, fontweight='bold', y=0.98)

# Create subplots
gs = fig.add_gridspec(3, 3, hspace=0.4, wspace=0.3, top=0.92, bottom=0.05, left=0.08, right=0.95)

# 1. Model Accuracy
ax1 = fig.add_subplot(gs[0, 0])
models = ['Category\nModel', 'Priority\nModel']
accuracy = [87.5, 84.2]
colors = ['#5B7FFF', '#FF6B6B']
bars1 = ax1.bar(models, accuracy, color=colors, alpha=0.8, edgecolor='black', linewidth=1.5)
ax1.axhline(y=75, color='green', linestyle='--', linewidth=2, label='Target (75%)', alpha=0.6)
ax1.set_ylabel('Accuracy (%)', fontsize=11, fontweight='bold')
ax1.set_title('ML Model Accuracy', fontsize=13, fontweight='bold', pad=10)
ax1.set_ylim(0, 100)
ax1.legend(loc='upper right', fontsize=9)
ax1.grid(axis='y', alpha=0.3)

# Add value labels on bars
for bar in bars1:
    height = bar.get_height()
    ax1.text(bar.get_x() + bar.get_width()/2., height + 1,
             f'{height}%', ha='center', va='bottom', fontsize=11, fontweight='bold')

# 2. Inference Time by Device
ax2 = fig.add_subplot(gs[0, 1])
devices = ['High-End\n(S22)', 'Mid-Range\n(Pixel 6a)', 'Budget\n(A32)']
category_times = [42, 58, 73]
priority_times = [38, 52, 68]

x = np.arange(len(devices))
width = 0.35

bars2a = ax2.bar(x - width/2, category_times, width, label='Category Model', 
                 color='#5B7FFF', alpha=0.8, edgecolor='black', linewidth=1.5)
bars2b = ax2.bar(x + width/2, priority_times, width, label='Priority Model', 
                 color='#FF6B6B', alpha=0.8, edgecolor='black', linewidth=1.5)

ax2.axhline(y=100, color='red', linestyle='--', linewidth=2, label='Max Target (100ms)', alpha=0.6)
ax2.set_ylabel('Inference Time (ms)', fontsize=11, fontweight='bold')
ax2.set_title('Inference Time Across Devices', fontsize=13, fontweight='bold', pad=10)
ax2.set_xticks(x)
ax2.set_xticklabels(devices, fontsize=9)
ax2.legend(loc='upper left', fontsize=9)
ax2.set_ylim(0, 120)
ax2.grid(axis='y', alpha=0.3)

# Add value labels
for bars in [bars2a, bars2b]:
    for bar in bars:
        height = bar.get_height()
        ax2.text(bar.get_x() + bar.get_width()/2., height + 2,
                 f'{int(height)}ms', ha='center', va='bottom', fontsize=9)

# 3. Model Size Comparison
ax3 = fig.add_subplot(gs[0, 2])
models_size = ['Category\nModel', 'Priority\nModel']
original_sizes = [4.8, 4.2]
optimized_sizes = [1.2, 1.1]

x = np.arange(len(models_size))
width = 0.35

bars3a = ax3.bar(x - width/2, original_sizes, width, label='Original (Keras)', 
                 color='#FFA500', alpha=0.8, edgecolor='black', linewidth=1.5)
bars3b = ax3.bar(x + width/2, optimized_sizes, width, label='Optimized (TFLite)', 
                 color='#4CAF50', alpha=0.8, edgecolor='black', linewidth=1.5)

ax3.set_ylabel('Model Size (MB)', fontsize=11, fontweight='bold')
ax3.set_title('Model Size Optimization', fontsize=13, fontweight='bold', pad=10)
ax3.set_xticks(x)
ax3.set_xticklabels(models_size, fontsize=9)
ax3.legend(loc='upper right', fontsize=9)
ax3.set_ylim(0, 6)
ax3.grid(axis='y', alpha=0.3)

# Add value labels
for bars in [bars3a, bars3b]:
    for bar in bars:
        height = bar.get_height()
        ax3.text(bar.get_x() + bar.get_width()/2., height + 0.1,
                 f'{height} MB', ha='center', va='bottom', fontsize=9)

# Add reduction annotation
ax3.text(0.5, 5.5, '75% Size Reduction', ha='center', fontsize=11, 
         fontweight='bold', color='green', 
         bbox=dict(boxstyle='round', facecolor='lightgreen', alpha=0.3))

# 4. Category Classification Precision
ax4 = fig.add_subplot(gs[1, :])
categories = ['Work', 'Shopping', 'Health', 'Personal', 'School', 'Home', 'Other']
precision = [93, 91, 88, 87, 86, 85, 82]
colors_cat = ['#9C27B0', '#4CAF50', '#E91E63', '#00BCD4', '#FFC107', '#3F51B5', '#607D8B']

bars4 = ax4.barh(categories, precision, color=colors_cat, alpha=0.8, edgecolor='black', linewidth=1.5)
ax4.axvline(x=75, color='red', linestyle='--', linewidth=2, label='Minimum Target', alpha=0.6)
ax4.set_xlabel('Precision (%)', fontsize=11, fontweight='bold')
ax4.set_title('Category Classification Precision Breakdown', fontsize=13, fontweight='bold', pad=10)
ax4.set_xlim(0, 100)
ax4.legend(loc='lower right', fontsize=9)
ax4.grid(axis='x', alpha=0.3)

# Add value labels
for i, (bar, val) in enumerate(zip(bars4, precision)):
    ax4.text(val + 1, bar.get_y() + bar.get_height()/2., f'{val}%', 
             va='center', fontsize=10, fontweight='bold')

# 5. Priority Classification Precision
ax5 = fig.add_subplot(gs[2, 0])
priorities = ['Urgent', 'Low', 'Normal', 'High']
priority_precision = [89, 87, 82, 81]
colors_pri = ['#F44336', '#9E9E9E', '#2196F3', '#FF9800']

bars5 = ax5.barh(priorities, priority_precision, color=colors_pri, alpha=0.8, 
                 edgecolor='black', linewidth=1.5)
ax5.axvline(x=70, color='red', linestyle='--', linewidth=2, label='Target (70%)', alpha=0.6)
ax5.set_xlabel('Precision (%)', fontsize=11, fontweight='bold')
ax5.set_title('Priority Prediction Precision', fontsize=13, fontweight='bold', pad=10)
ax5.set_xlim(0, 100)
ax5.legend(loc='lower right', fontsize=9)
ax5.grid(axis='x', alpha=0.3)

# Add value labels
for bar, val in zip(bars5, priority_precision):
    ax5.text(val + 1, bar.get_y() + bar.get_height()/2., f'{val}%', 
             va='center', fontsize=10, fontweight='bold')

# 6. Application Performance Metrics (Table-style)
ax6 = fig.add_subplot(gs[2, 1:])
ax6.axis('off')

metrics_data = [
    ['Metric', 'Value', 'Target', 'Status'],
    ['Average Frame Rate', '60 FPS', '60 FPS', '✓'],
    ['Task Creation Time', '3-5 sec', '< 10 sec', '✓'],
    ['App Launch Time', '1.2 sec', '< 2 sec', '✓'],
    ['Data Persistence', '< 10 ms', '< 50 ms', '✓'],
    ['Total App Size', '15.3 MB', '< 50 MB', '✓'],
    ['Battery Usage', '< 2%/hour', '< 5%/hour', '✓'],
    ['Memory Footprint', '< 50 MB', '< 100 MB', '✓'],
]

table = ax6.table(cellText=metrics_data, cellLoc='left', loc='center',
                  colWidths=[0.35, 0.25, 0.25, 0.15])

table.auto_set_font_size(False)
table.set_fontsize(10)
table.scale(1, 2.5)

# Style header row
for i in range(4):
    cell = table[(0, i)]
    cell.set_facecolor('#5B7FFF')
    cell.set_text_props(weight='bold', color='white', fontsize=11)

# Style data rows
for i in range(1, len(metrics_data)):
    for j in range(4):
        cell = table[(i, j)]
        if j == 3:  # Status column
            cell.set_facecolor('#4CAF50')
            cell.set_text_props(weight='bold', color='white', fontsize=12)
        elif i % 2 == 0:
            cell.set_facecolor('#f0f0f0')

ax6.set_title('Application Performance Metrics Summary', fontsize=13, 
              fontweight='bold', pad=20)

# Add footer text
fig.text(0.5, 0.01, 'Figure 1: Comprehensive performance analysis of Smart To-Do application including ML model accuracy, ' +
         'inference times, optimization results, and application metrics',
         ha='center', fontsize=10, style='italic', wrap=True)

# Save figure
plt.savefig('/Users/emirhansal/Documents/Projects/pp/my_to_do/results_figure.png', 
            dpi=300, bbox_inches='tight', facecolor='white')
print("✓ Figure saved as 'results_figure.png'")
print(f"  Location: /Users/emirhansal/Documents/Projects/pp/my_to_do/results_figure.png")
print(f"  Resolution: 4800x3000 pixels (300 DPI)")
print(f"  Format: PNG")

plt.show()

